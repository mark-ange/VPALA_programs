const CONFIG = Object.freeze({
  ORG_NAME: 'OSA - LUNAS',
  SHEET_NAME: 'OSA DTR',

  // Model cascade ordered strictly from MOST ADVANCED -> LOWEST
  MODEL_PRIORITY: Object.freeze([
    'gemini-4-hydrogen',      // 1. Most advanced (Gemini 4)
    'gemini-3.8-flash',       // 2. Latest Gemini 3 Flash
    'gemini-3.6-flash',       // 3. Previous-gen Gemini 3 Flash
    'gemini-3.5-flash-lite',  // 4. Newer Flash-Lite
    'gemini-3.1-flash-lite'   // 5. Lowest fallback Flash-Lite
  ]),
  PRIMARY_MODEL: 'gemini-4-hydrogen',
  VERIFY_MODEL: 'gemini-4-hydrogen',
  GEMINI_BASE_ENDPOINT: 'https://generativelanguage.googleapis.com/v1beta/models/',

  OCR_TEMPERATURE: 0.0,                 // 0.0 for strict, literal digit & handwriting reading
  OCR_RETRIES_PER_MODEL: 3,             // Retries per model before stepping down the cascade
  ENABLE_MESSY_HANDWRITING_RETRY: true, // Auto Pass-2 re-read when handwriting is unclear or hours mismatch
  HANDWRITING_CONFIDENCE_THRESHOLD: 75, // Flag time cells below this confidence for quick review
  MAX_FILES_PER_BATCH: 12,
  RUN_TIME_BUDGET_MS: 3.5 * 60 * 1000,
  THROTTLE_MS: 8500,

  TARGET_YEAR_FULL: 2026,
  TARGET_MONTHS: [11, 12],

  HOURS_MISMATCH_TOLERANCE: 0.25,

  // Strict encoding rules
  ONLY_KNOWN_SURNAMES: true,           // Encode ONLY the 20 last names below (skip any unlisted names)
  REQUIRE_SUPERVISOR_SIGNATURE: false, // Encode unsigned DTRs normally without flagging for review

  // Set true ONLY after all scholars' DTRs for a week are uploaded (marks non-submitting scholars absent for that week)
  INCLUDE_UNSUBMITTED_WEEKS: false,

  // Exact actual Time In to Time Out (down to the last minute).
  // Set USE_DUTY_WINDOWS to true ONLY if you want to clip hours strictly inside DUTY_WINDOWS.
  USE_DUTY_WINDOWS: false,
  DUTY_WINDOWS: Object.freeze([
    Object.freeze({ start: '7:30 AM', end: '12:30 PM' }),
    Object.freeze({ start: '1:00 PM', end: '5:30 PM' })
  ]),

  FOLDER_NAMES: Object.freeze({
    ROOT: 'OSA DTRs',
    PENDING: 'OSA DTRs Pending Scans',
    SKIPPED: 'Skip DTRs'
  }),

  SKIP_TAG: '[OSA_DTR_SKIP]',

  RUN_LOG_SHEET_NAME: 'OSA DTR Run Log',
  TOTALS_SHEET_NAME: 'OSA Duty Hours Totals',
  ATTENDANCE_CHARTS_SHEET_NAME: 'OSA Attendance Charts',
  ABSENCE_COMP_SHEET_NAME: 'OSA Absences & Compensation',

  KNOWN_SURNAMES: Object.freeze([
    'ABELLANO', 'ABSIN', 'AMPER', 'AMPLAYO', 'ARIZA',
    'BABAO', 'BASLOT', 'BULAC', 'BUNGALON', 'EBABACOL',
    'ELLO', 'GAAN', 'GUANGCO', 'LIPAOPAO', 'LOMONSOD',
    'NOYNAY', 'PACUIN', 'PIMPING', 'SEROJE', 'TALLE'
  ]),

  KNOWN_AREAS: Object.freeze([
    'Checkers'
  ])
});

const MONTH_NAMES = Object.freeze([
  '', 'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December'
]);

const DAY_NAMES = Object.freeze([
  'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'
]);

/**
 * Official Checkers Schedule Baseline (2nd Sem 2026-2027)
 * Used to detect absences on scheduled days, track compensation/make-up duty hours,
 * and flag suspicious ":00" vs ":30" digit misreads for Pass-2 pixel re-verification.
 */
const SCHOLAR_SCHEDULES = Object.freeze({
  ABELLANO: {
    campuses: ['Office'],
    days: {
      Monday:    [{ start: '8:00 AM', end: '12:00 PM', campus: 'Office', area: 'Office (Encoder/Monitoring)' }],
      Tuesday:   [{ start: '8:00 AM', end: '12:00 PM', campus: 'Office', area: 'Office (Encoder/Monitoring)' }],
      Thursday:  [{ start: '8:00 AM', end: '12:00 PM', campus: 'Office', area: 'Office (Encoder/Monitoring)' }],
      Friday:    [{ start: '8:00 AM', end: '12:00 PM', campus: 'Office', area: 'Office (Encoder/Monitoring)' }],
      Saturday:  [{ start: '8:00 AM', end: '12:00 PM', campus: 'Office', area: 'Office (Encoder/Monitoring)' }]
    }
  },
  ABSIN: {
    campuses: ['MAIN', 'RNP'],
    days: {
      Monday:    [{ start: '7:30 AM', end: '12:00 PM', campus: 'RNP', area: '2nd Floor' }],
      Tuesday:   [
        { start: '7:30 AM', end: '12:00 PM', campus: 'RNP', area: '2nd Floor' },
        { start: '1:00 PM', end: '5:00 PM', campus: 'RNP', area: '2nd Floor' }
      ],
      Thursday:  [{ start: '7:30 AM', end: '12:00 PM', campus: 'RNP', area: '2nd Floor' }],
      Saturday:  [
        { start: '7:30 AM', end: '12:00 PM', campus: 'RNP', area: '3rd Floor' },
        { start: '1:00 PM', end: '5:00 PM', campus: 'MAIN', area: 'WAC (1st-5th Floor)' }
      ]
    }
  },
  AMPER: {
    campuses: ['MAIN', 'PDR'],
    days: {
      Monday:    [
        { start: '7:30 AM', end: '12:00 PM', campus: 'PDR', area: '4th Floor' },
        { start: '1:00 PM', end: '3:30 PM', campus: 'PDR', area: '3rd Floor' }
      ],
      Wednesday: [
        { start: '7:30 AM', end: '12:00 PM', campus: 'PDR', area: '3rd Floor' },
        { start: '1:00 PM', end: '5:00 PM', campus: 'MAIN', area: 'WAC (1st-5th Floor)' }
      ],
      Thursday:  [
        { start: '7:30 AM', end: '12:00 PM', campus: 'PDR', area: '4th Floor' },
        { start: '1:00 PM', end: '3:30 PM', campus: 'PDR', area: '4th Floor' }
      ],
      Saturday:  [{ start: '7:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'WAC (1st-5th Floor)' }]
    }
  },
  AMPLAYO: {
    campuses: ['MAIN'],
    days: {
      Tuesday:   [
        { start: '7:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'EAC (1st-5th Floor)' },
        { start: '1:00 PM', end: '5:00 PM', campus: 'MAIN', area: 'SAC (EENG)' }
      ],
      Friday:    [
        { start: '7:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'EAC (1st-5th Floor)' },
        { start: '1:00 PM', end: '5:00 PM', campus: 'MAIN', area: 'SAC (1st-5th Floor)' }
      ],
      Saturday:  [
        { start: '7:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'SAC (EENG)' },
        { start: '1:00 PM', end: '5:00 PM', campus: 'MAIN', area: 'EAC (1st-5th Floor)' }
      ]
    }
  },
  ARIZA: {
    campuses: ['MAIN'],
    days: {
      Monday:    [
        { start: '10:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'SAC (1st-5th Floor)' },
        { start: '1:00 PM', end: '3:30 PM', campus: 'MAIN', area: 'EAC (1st-5th Floor)' }
      ],
      Tuesday:   [
        { start: '9:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'SAC (1st-5th Floor)' },
        { start: '1:00 PM', end: '5:00 PM', campus: 'MAIN', area: 'SAC (1st-5th Floor)' }
      ],
      Wednesday: [{ start: '7:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'SAC (1st-5th Floor)' }],
      Thursday:  [
        { start: '9:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'SAC (1st-5th Floor)' },
        { start: '1:00 PM', end: '5:00 PM', campus: 'MAIN', area: 'EAC (1st-5th Floor)' }
      ],
      Friday:    [
        { start: '10:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'SAC (EENG)' },
        { start: '1:00 PM', end: '5:00 PM', campus: 'MAIN', area: 'SAC (EENG)' }
      ]
    }
  },
  BABAO: {
    campuses: ['MAIN'],
    days: {
      Monday:    [
        { start: '7:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'EAC (1st-5th Floor)' },
        { start: '3:30 PM', end: '5:00 PM', campus: 'MAIN', area: 'EAC (1st-5th Floor)' }
      ],
      Tuesday:   [{ start: '7:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'EAC (1st-5th Floor)' }],
      Wednesday: [
        { start: '7:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'EAC (1st-5th Floor)' },
        { start: '1:00 PM', end: '3:30 PM', campus: 'MAIN', area: 'EAC (1st-5th Floor)' }
      ],
      Thursday:  [{ start: '7:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'EAC (1st-5th Floor)' }],
      Friday:    [{ start: '7:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'EAC (1st-5th Floor)' }]
    }
  },
  BASLOT: {
    campuses: ['MAIN'],
    days: {
      Monday:    [
        { start: '7:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'WAC (1st-5th Floor)' },
        { start: '1:00 PM', end: '5:00 PM', campus: 'MAIN', area: 'WAC (1st-5th Floor)' }
      ],
      Tuesday:   [{ start: '7:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'WAC (1st-5th Floor)' }],
      Wednesday: [{ start: '7:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'WAC (1st-5th Floor)' }],
      Thursday:  [{ start: '1:00 PM', end: '5:00 PM', campus: 'MAIN', area: 'WAC (1st-5th Floor)' }],
      Friday:    [{ start: '7:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'WAC (1st-5th Floor)' }]
    }
  },
  BULAC: {
    campuses: ['PDR'],
    days: {
      Monday:    [
        { start: '7:30 AM', end: '12:00 PM', campus: 'PDR', area: 'Unlabeled (left of 3rd Floor)' },
        { start: '1:00 PM', end: '3:30 PM', campus: 'PDR', area: 'Unlabeled (left of 3rd Floor)' }
      ],
      Tuesday:   [
        { start: '7:30 AM', end: '12:00 PM', campus: 'PDR', area: '3rd Floor' },
        { start: '1:00 PM', end: '3:30 PM', campus: 'PDR', area: '3rd Floor' }
      ],
      Thursday:  [
        { start: '7:30 AM', end: '12:00 PM', campus: 'PDR', area: '3rd Floor' },
        { start: '1:00 PM', end: '3:30 PM', campus: 'PDR', area: '3rd Floor' }
      ],
      Friday:    [
        { start: '7:30 AM', end: '12:00 PM', campus: 'PDR', area: 'Partner (left of 3rd Floor)' },
        { start: '1:00 PM', end: '3:30 PM', campus: 'PDR', area: '3rd Floor' }
      ],
      Saturday:  [
        { start: '7:30 AM', end: '12:00 PM', campus: 'PDR', area: '3rd Floor' },
        { start: '1:00 PM', end: '3:30 PM', campus: 'PDR', area: '3rd Floor' }
      ]
    }
  },
  BUNGALON: {
    campuses: ['PDR'],
    days: {
      Wednesday: [
        { start: '7:30 AM', end: '12:00 PM', campus: 'PDR', area: '4th Floor' },
        { start: '1:00 PM', end: '3:30 PM', campus: 'PDR', area: '4th Floor' }
      ],
      Thursday:  [{ start: '1:00 PM', end: '5:00 PM', campus: 'PDR', area: '4th Floor' }],
      Friday:    [
        { start: '7:30 AM', end: '12:00 PM', campus: 'PDR', area: '4th Floor' },
        { start: '1:00 PM', end: '5:00 PM', campus: 'PDR', area: '4th Floor' }
      ],
      Saturday:  [
        { start: '7:30 AM', end: '12:00 PM', campus: 'PDR', area: '4th Floor' },
        { start: '1:00 PM', end: '3:30 PM', campus: 'PDR', area: '4th Floor' }
      ]
    }
  },
  EBABACOL: {
    campuses: ['MAIN'],
    days: {
      Monday:    [{ start: '1:00 PM', end: '5:00 PM', campus: 'MAIN', area: 'SAC (1st-5th Floor)' }],
      Wednesday: [{ start: '1:00 PM', end: '5:00 PM', campus: 'MAIN', area: 'SAC (1st-5th Floor)' }],
      Thursday:  [{ start: '1:00 PM', end: '5:00 PM', campus: 'MAIN', area: 'SAC (1st-5th Floor)' }],
      Friday:    [{ start: '7:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'SAC (1st-5th Floor)' }],
      Saturday:  [
        { start: '7:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'SAC (1st-5th Floor)' },
        { start: '1:00 PM', end: '5:00 PM', campus: 'MAIN', area: 'SAC (1st-5th Floor)' }
      ]
    }
  },
  ELLO: {
    campuses: ['PDR', 'RNP'],
    days: {
      Wednesday: [
        { start: '7:30 AM', end: '12:00 PM', campus: 'PDR', area: '4th Floor' },
        { start: '1:00 PM', end: '5:00 PM', campus: 'RNP', area: '2nd Floor' }
      ],
      Friday:    [
        { start: '7:30 AM', end: '12:00 PM', campus: 'RNP', area: '3rd Floor' },
        { start: '1:00 PM', end: '5:00 PM', campus: 'PDR', area: '4th Floor' }
      ],
      Saturday:  [
        { start: '7:30 AM', end: '12:00 PM', campus: 'PDR', area: '4th Floor' },
        { start: '1:00 PM', end: '5:00 PM', campus: 'PDR', area: '4th Floor' }
      ]
    }
  },
  GAAN: {
    campuses: ['RNP'],
    days: {
      Monday:    [
        { start: '7:30 AM', end: '12:00 PM', campus: 'RNP', area: '3rd Floor' },
        { start: '1:00 PM', end: '5:00 PM', campus: 'RNP', area: '3rd Floor' }
      ],
      Tuesday:   [{ start: '1:00 PM', end: '5:00 PM', campus: 'RNP', area: '1st Floor' }],
      Thursday:  [
        { start: '7:30 AM', end: '12:00 PM', campus: 'RNP', area: '3rd Floor' },
        { start: '2:30 PM', end: '5:00 PM', campus: 'RNP', area: '3rd Floor' }
      ],
      Friday:    [{ start: '1:00 PM', end: '5:00 PM', campus: 'RNP', area: '3rd Floor' }]
    }
  },
  GUANGCO: {
    campuses: ['PDR'],
    days: {
      Monday:    [{ start: '7:30 AM', end: '12:00 PM', campus: 'PDR', area: '3rd Floor' }],
      Tuesday:   [{ start: '1:00 PM', end: '5:00 PM', campus: 'PDR', area: 'Unlabeled (left of 3rd Floor)' }],
      Wednesday: [
        { start: '7:30 AM', end: '10:30 AM', campus: 'PDR', area: '3rd Floor' },
        { start: '11:30 AM', end: '12:00 PM', campus: 'PDR', area: '3rd Floor' },
        { start: '1:00 PM', end: '5:00 PM', campus: 'PDR', area: 'Unlabeled (left of 3rd Floor)' }
      ],
      Thursday:  [{ start: '7:30 AM', end: '12:00 PM', campus: 'PDR', area: 'Unlabeled (left of 3rd Floor)' }],
      Friday:    [{ start: '2:30 PM', end: '5:00 PM', campus: 'PDR', area: 'Unlabeled (left of 3rd Floor)' }],
      Saturday:  [{ start: '2:30 PM', end: '5:00 PM', campus: 'PDR', area: 'Unlabeled (left of 3rd Floor)' }]
    }
  },
  LIPAOPAO: {
    campuses: ['RNP'],
    days: {
      Monday:    [
        { start: '10:30 AM', end: '12:00 PM', campus: 'RNP', area: '2nd Floor' },
        { start: '2:30 PM', end: '5:00 PM', campus: 'RNP', area: '1st Floor' }
      ],
      Tuesday:   [{ start: '1:00 PM', end: '5:00 PM', campus: 'RNP', area: '2nd Floor' }],
      Wednesday: [
        { start: '7:30 AM', end: '12:00 PM', campus: 'RNP', area: '2nd Floor' },
        { start: '1:00 PM', end: '5:00 PM', campus: 'RNP', area: '1st Floor' }
      ],
      Thursday:  [{ start: '2:00 PM', end: '5:00 PM', campus: 'RNP', area: '1st Floor' }], // 3.00 hrs -> Weekly total = 23.50 hrs
      Friday:    [{ start: '1:00 PM', end: '5:00 PM', campus: 'RNP', area: '1st Floor' }]
    }
  },
  LOMONSOD: {
    campuses: ['MAIN'],
    days: {
      Monday:    [
        { start: '7:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'SAC (EENG)' },
        { start: '1:00 PM', end: '5:00 PM', campus: 'MAIN', area: 'SAC (EENG)' }
      ],
      Tuesday:   [{ start: '7:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'SAC (EENG)' }],
      Wednesday: [{ start: '7:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'SAC (EENG)' }],
      Thursday:  [
        { start: '7:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'SAC (EENG)' },
        { start: '1:00 PM', end: '5:00 PM', campus: 'MAIN', area: 'SAC (EENG)' }
      ]
    }
  },
  NOYNAY: {
    campuses: ['PDR'],
    days: {
      Monday:    [{ start: '1:00 PM', end: '5:00 PM', campus: 'PDR', area: '4th Floor' }],
      Wednesday: [{ start: '1:00 PM', end: '5:00 PM', campus: 'PDR', area: '4th Floor' }],
      Thursday:  [{ start: '1:00 PM', end: '5:00 PM', campus: 'PDR', area: 'Unlabeled (left of 3rd Floor)' }],
      Friday:    [{ start: '1:00 PM', end: '5:00 PM', campus: 'PDR', area: 'Partner (left of 3rd Floor)' }],
      Saturday:  [
        { start: '7:30 AM', end: '12:00 PM', campus: 'PDR', area: '3rd Floor' },
        { start: '1:00 PM', end: '5:00 PM', campus: 'PDR', area: '3rd Floor' }
      ]
    }
  },
  PACUIN: {
    campuses: ['MAIN', 'RNP'],
    days: {
      Monday:    [{ start: '1:00 PM', end: '5:00 PM', campus: 'MAIN', area: 'EAC (1st-5th Floor)' }],
      Wednesday: [
        { start: '7:30 AM', end: '12:00 PM', campus: 'RNP', area: '3rd Floor' },
        { start: '1:00 PM', end: '5:00 PM', campus: 'RNP', area: '3rd Floor' }
      ],
      Thursday:  [{ start: '1:00 PM', end: '5:00 PM', campus: 'MAIN', area: 'EAC (1st-5th Floor)' }],
      Friday:    [{ start: '7:30 AM', end: '12:00 PM', campus: 'RNP', area: '2nd Floor' }],
      Saturday:  [{ start: '7:30 AM', end: '12:00 PM', campus: 'RNP', area: '2nd Floor' }]
    }
  },
  PIMPING: {
    campuses: ['MAIN'],
    days: {
      Monday:    [{ start: '7:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'SAC (1st-5th Floor)' }],
      Tuesday:   [{ start: '7:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'WAC (1st-5th Floor)' }],
      Wednesday: [{ start: '7:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'WAC (1st-5th Floor)' }],
      Thursday:  [{ start: '7:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'WAC (1st-5th Floor)' }],
      Friday:    [{ start: '7:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'WAC (1st-5th Floor)' }],
      Saturday:  [{ start: '7:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'EAC (1st-5th Floor)' }]
    }
  },
  SEROJE: {
    campuses: ['RNP'],
    days: {
      Monday:    [{ start: '7:30 AM', end: '12:00 PM', campus: 'RNP', area: '1st Floor' }],
      Tuesday:   [{ start: '7:30 AM', end: '12:00 PM', campus: 'RNP', area: '1st Floor' }],
      Wednesday: [{ start: '7:30 AM', end: '12:00 PM', campus: 'RNP', area: '1st Floor' }],
      Thursday:  [{ start: '7:30 AM', end: '12:00 PM', campus: 'RNP', area: '1st Floor' }],
      Friday:    [{ start: '7:30 AM', end: '12:00 PM', campus: 'RNP', area: '1st Floor' }],
      Saturday:  [{ start: '7:30 AM', end: '12:00 PM', campus: 'RNP', area: '1st Floor' }]
    }
  },
  TALLE: {
    campuses: ['MAIN'],
    days: {
      Monday:    [
        { start: '7:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'NAC (1st-5th Floor)' },
        { start: '1:00 PM', end: '5:00 PM', campus: 'MAIN', area: 'NAC (1st-5th Floor)' }
      ],
      Tuesday:   [{ start: '7:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'NAC (1st-5th Floor)' }],
      Wednesday: [{ start: '7:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'NAC (1st-5th Floor)' }],
      Thursday:  [{ start: '1:00 PM', end: '5:00 PM', campus: 'MAIN', area: 'NAC (1st-5th Floor)' }],
      Friday:    [{ start: '7:30 AM', end: '12:00 PM', campus: 'MAIN', area: 'NAC (1st-5th Floor)' }]
    }
  }
});

const HANDWRITING_MISREADS = Object.freeze({
  surnames: {
    'AMPER': [
      'AMPERS', 'AMPE', 'ANPER', 'AMPR', 'AMP3R',
      'AMPFR', 'AMBER', '4MPER', 'AMPEK', 'AMPIR'
    ],
    'ABSIN': [
      'ABSI', 'ABSINN', 'AB5IN', 'A8SIN', 'ABS1N',
      'ABSIM', 'APSIN', 'ABZIN', 'ABSEN', 'ABSLN'
    ],
    'BULAC': [
      'BULAK', 'BULACC', 'BULA', '8ULAC', 'RULAC',
      'DULAC', 'BULAG', 'BULAO', 'BUL4C', 'BUIAC'
    ],
    'PACUIN': [
      'PACUN', 'PACIN', 'PACUINN', 'PACUIM', 'PACVIN',
      'PACUM', 'PACON', 'RACUIN', 'PAQUIN', 'PACLN',
      'PACUNN', 'PACU1N', 'PACUI', 'PACIUIN', 'PACCIN'
    ],
    'LOMONSOD': [
      'LOMONSAD', 'LOMOND', 'LOMONSO', 'LOMONS0D', 'LOMOSOD',
      'LUMONSOD', 'LOMONZOD', 'LOMON5OD', 'IOMONSOD', 'LOMONSOO',
      'LOMONSOB', 'LOMONSD', 'LOMONSUD', 'LONONSOD', 'LOMONSO0'
    ],
    'GAAN': [
      'GAON', 'GAIN', 'GAANN', 'GAAM', 'GAAH',
      'CAAN', '6AAN', 'QAAN', 'GAAR', 'GAUN',
      'GOAN', 'GA4N', 'GAA', 'GRAN', 'SAAN'
    ],
    'TALLE': [
      'TALLY', 'TALI', 'TALLEE', 'TALL', 'TALLC',
      'TALIE', 'TAILE', 'TALLO', 'FALLE', '7ALLE',
      'TALL3', 'TALEE', 'TOLLE', 'TALLF', 'TA11E'
    ],
    'BASLOT': [
      'BASLAT', 'BASLOTT', 'BASLO', 'BASL0T', 'BA5LOT',
      '8ASLOT', 'BASLUT', 'BASLOF', 'BASLO7', 'RASLOT',
      'BASLCT', 'BAS1OT', 'BASOT', 'DASLOT', 'BAZLOT'
    ],
    'ABELLANO': [
      'ABELANO', 'ABELYANO', 'ABELLANOO', 'ABELLAN', 'ABELLAN0',
      'ABELLAMO', 'ABELLANU', 'ABELLANA', 'A8ELLANO', 'ABELLARO',
      'ABEILANO', 'ABELLNO', 'ABELLAND', 'ABE11ANO', 'ABELLANC'
    ],
    'EBABACOL': [
      'EBABACOLL', 'EBABACO', 'EBABAC0L', 'EBABACAL', 'EBABACUL',
      'E8ABACOL', 'EBABACOL1', 'EBABAC01', 'CBABACOL', 'EBABACDL',
      'EBABACOO', 'EBABACL', 'ERABACOL', 'FBABACOL', 'EBABACOT'
    ],
    'ELLO': [
      'ELLOO', 'ELL', 'ELL0', 'E11O', 'ELIO',
      'EILO', 'CLLO', 'FLLO', 'ELLD', 'ELLU',
      'ELLA', 'ELLC', 'EL1O', 'E1LO', '3LLO'
    ],
    'PIMPING': [
      'PIMPIN', 'PIMPINGG', 'PIMP1NG', 'PIMPING6', 'PIMPIMG',
      'PINPING', 'RIMPING', 'PIMPINGC', 'PIMPINGQ', 'PIMRING',
      'PIMPIG', 'PLMPING', 'PIMP1N', 'PIMPNO', 'P1MPING'
    ],
    'NOYNAY': [
      'NOYNAYY', 'NOYNA', 'N0YNAY', 'NOYNAU', 'NOYNAV',
      'NOYNAJ', 'MOYNAY', 'NOYMAY', 'NOYN4Y', 'NOINAY',
      'NOYNAY1', 'NOYNRY', 'HOYNAY', 'NOYNAI', 'NOYNGY'
    ],
    'GUANGCO': [
      'GUANGCOO', 'GUANGC', 'GUANGC0', 'GUANGCD', 'GUANGGO',
      'GUANGO', 'GUANCCO', 'GUANGCU', 'GUANGCA', '6UANGCO',
      'CUANGCO', 'GUANGQO', 'GVANGCO', 'GUANGCE', 'QUANGCO'
    ],
    'BUNGALON': [
      'BUNGALONN', 'BUNGALO', 'BUNGAL0N', 'BUNGALOM', 'BUNGALAN',
      'BUNGALUN', '8UNGALON', 'RUNGALON', 'BUNGALOR', 'BUNGALOH',
      'BUNGALCN', 'BUNGAL1N', 'BUNGALN', 'DUNGALON', 'BUNGALDN'
    ],
    'ARIZA': [
      'ARIZAA', 'ARIZ', 'ARI2A', 'ARISA', 'ARIZO',
      'ARIZU', 'AR1ZA', 'ARLZA', 'APIZA', 'ARIZ4',
      'ARIZA1', 'ARIZE', '4RIZA', 'ARIZQ', 'AR1SA'
    ],
    'AMPLAYO': [
      'AMPLAYOO', 'AMPLAY', 'AMPLAY0', 'AMPLAYD', 'AMPLAYU',
      'ANPLAYO', 'AMPLAVO', 'AMPLAJO', 'AMPLANO', 'AMRLAYO',
      'AMPIAYO', 'AMPLAYC', 'AMPLAYA', 'AMPL4YO', '4MPLAYO'
    ],
    'BABAO': [
      'BABAOO', 'BABA', 'BABA0', 'BABAD', 'BABAU',
      '8ABAO', 'RABAO', 'BABAC', 'BABAA', 'BABAO1',
      'BAB4O', 'BABAQ', 'DABAO', 'BA8AO', 'BARAO'
    ],
    'LIPAOPAO': [
      'LIPAOPAOO', 'LIPAOPA', 'LIPAPAO', 'LIPAUPAO', 'LIPA0PA0',
      'LIPA0PAO', 'LIPAOPA0', 'LIPAOPAD', 'LIPAOPAU', 'L1PAOPAO',
      'IIPAOPAO', 'LIRAOPAO', 'LIPAORAO', 'LIPACPAO', 'LIPAOPAC',
      'LIPAOPAA', 'LIPAOPO', 'LIPAOP0'
    ],
    'SEROJE': [
      'SEROJEE', 'SEROJ', 'SEROIE', 'SEROJI', 'SIROJE',
      'SER0JE', '5EROJE', 'ZEROJE', 'SEROJC', 'SEROJF',
      'SEROJL', 'SEROLE', 'SEROGE', 'SEROJO', 'SERDJE',
      'SERO1E', 'CEROJE', 'SEROYE'
    ]
  },
  areas: {
    'Checkers': ['CHECKER', 'CHECKERS', 'CHEKERS', 'CHECKRS', 'CHECHERS', 'PASEO CHECKERS', 'OSA CHECKERS']
  }
});

const COLUMNS = Object.freeze({
  TIMESTAMP: 0,
  SCHOLAR_NAME: 1,
  AREA: 2,
  WEEK_PERIOD: 3,
  DATE: 4,
  TIME_IN_1: 5,
  TIME_OUT_1: 6,
  TIME_IN_2: 7,
  TIME_OUT_2: 8,
  TIME_IN_3: 9,
  TIME_OUT_3: 10,
  DAILY_HOURS_TEXT: 11, // Visual audit / OCR cross-check only; ignored in numeric totals
  DAILY_HOURS_NUM: 12,  // Primary source for all weekly/daily/monthly/yearly totals
  SUPERVISOR_SIGNED: 13,
  OVERALL_TOTAL_HOURS: 14,
  TARDY: 15,
  ABSENT: 16,
  CHECKED_BY: 17,
  FILE_NAME: 18,
  STATUS: 19
});

const HEADERS = [
  'Timestamp', 'Scholar Name', 'Area of Assignment', 'Week Period Covered',
  'Date', 'Time In 1', 'Time Out 1', 'Time In 2', 'Time Out 2',
  'Time In 3', 'Time Out 3', 'Daily Hours (Written)', 'Daily Hours (Numeric)',
  'Supervisor Signed', 'Overall Total Hours', 'Tardy', 'Absent',
  'Checked By', 'File Name', 'Status / Review Reason'
];

function onOpen() {
  SpreadsheetApp.getUi().createMenu('📋 OSA DTR Tools')
    .addItem('Scan Pending Scans Now', 'scanDTRReportsOSA')
    .addItem('Setup Scholar Folders', 'setupScholarFolders')
    .addItem('Retry Skipped Files', 'retrySkippedFiles')
    .addItem('Set Target Month & Year', 'setTargetMonthYear')
    .addSeparator()
    .addItem('Start Auto-Scanner (Every 5 Mins)', 'createFiveMinuteTrigger')
    .addItem('Stop Auto-Scanner', 'deleteTriggers')
    .addSeparator()
    .addItem('Generate Duty Hours, Absences & Charts', 'generateDutyHoursAndAttendanceReport')
    .addItem('Generate All Summaries & Charts', 'generateDTRSummaryOSANow')
    .addItem('Setup / Reset Sheet', 'setupSheetHeaders')
    .addToUi();
}

function setupScholarFolders() {
  const folders = getDriveFolders_();
  const count = Object.keys(folders.scholarFolders).length;
  SpreadsheetApp.getActive().toast(
    `"${CONFIG.FOLDER_NAMES.ROOT}" ready with "${CONFIG.FOLDER_NAMES.PENDING}", "${CONFIG.FOLDER_NAMES.SKIPPED}", and ${count} scholar folders.`,
    'Folder Setup Complete',
    6
  );
}

function retrySkippedFiles() {
  const folders = getDriveFolders_();
  const iter = folders.skipped.getFiles();
  let movedCount = 0;

  while (iter.hasNext()) {
    const file = iter.next();
    try {
      file.setDescription('');
    } catch (e) {
      console.error('Failed to clear description:', e);
    }
    safeMove_(file, folders.pending);
    movedCount++;
  }

  SpreadsheetApp.getActive().toast(
    movedCount > 0
      ? `Moved ${movedCount} file(s) from ${CONFIG.FOLDER_NAMES.SKIPPED} back to ${CONFIG.FOLDER_NAMES.PENDING}.`
      : `No files found in ${CONFIG.FOLDER_NAMES.SKIPPED}.`,
    'Retry Skipped Files',
    6
  );
}

function setTargetMonthYear() {
  const ui = SpreadsheetApp.getUi();
  const current = getTargetDateConfig_();

  const monthPrompt = ui.prompt(
    'Set Target Month(s)',
    `Current setting: ${formatTargetMonthsLabel_(current.months)} ${current.year}\n\n` +
    'Enter month number(s) (1-12) or month names to scan.\n' +
    'Separate multiple months with commas (e.g. "11" or "11, 12" or "Nov, Dec"):',
    ui.ButtonSet.OK_CANCEL
  );
  if (monthPrompt.getSelectedButton() !== ui.Button.OK) return;

  const parsedMonths = parseMonthsInput_(monthPrompt.getResponseText());
  if (!parsedMonths) {
    ui.alert('Invalid Month Input', 'Please enter valid month numbers (1-12) or month names separated by commas.', ui.ButtonSet.OK);
    return;
  }

  const yearPrompt = ui.prompt(
    'Set Target Year',
    `Current year: ${current.year}\n\nEnter the 4-digit year to scan (e.g. 2026):`,
    ui.ButtonSet.OK_CANCEL
  );
  if (yearPrompt.getSelectedButton() !== ui.Button.OK) return;

  const yearText = yearPrompt.getResponseText().trim();
  if (!/^\d{4}$/.test(yearText)) {
    ui.alert('Invalid Year', 'Please enter a valid 4-digit year (e.g. 2026).', ui.ButtonSet.OK);
    return;
  }

  const targetYear = parseInt(yearText, 10);
  const props = PropertiesService.getScriptProperties();
  props.setProperty('TARGET_MONTHS', JSON.stringify(parsedMonths));
  props.setProperty('TARGET_YEAR', String(targetYear));

  SpreadsheetApp.getActive().toast(
    `Scan target updated to: ${formatTargetMonthsShort_(parsedMonths)} ${targetYear}`,
    'Target Date Saved',
    6
  );
}

function getTargetDateConfig_() {
  const props = PropertiesService.getScriptProperties();
  let months = CONFIG.TARGET_MONTHS.slice();
  let year = CONFIG.TARGET_YEAR_FULL;

  try {
    const savedMonths = props.getProperty('TARGET_MONTHS');
    if (savedMonths) {
      const parsed = JSON.parse(savedMonths);
      if (Array.isArray(parsed) && parsed.length > 0) {
        months = parsed.map(Number).filter(m => m >= 1 && m <= 12);
      }
    }
  } catch (e) {
    console.warn('Invalid TARGET_MONTHS property, using default:', e);
  }

  const savedYear = parseInt(props.getProperty('TARGET_YEAR'), 10);
  if (!isNaN(savedYear) && savedYear >= 2000 && savedYear <= 2100) {
    year = savedYear;
  }

  return { months: months.length ? months : CONFIG.TARGET_MONTHS.slice(), year };
}

function parseMonthsInput_(raw) {
  const nameMap = {
    jan: 1, january: 1, feb: 2, february: 2, mar: 3, march: 3,
    apr: 4, april: 4, may: 5, jun: 6, june: 6,
    jul: 7, july: 7, aug: 8, august: 8, sep: 9, sept: 9, september: 9,
    oct: 10, october: 10, nov: 11, november: 11, dec: 12, december: 12
  };
  const tokens = String(raw || '').split(/[\s,;&/]+/).filter(Boolean);
  const months = new Set();

  for (const token of tokens) {
    const clean = token.toLowerCase().trim();
    if (/^\d{1,2}$/.test(clean)) {
      const num = parseInt(clean, 10);
      if (num >= 1 && num <= 12) months.add(num);
      else return null;
    } else if (nameMap[clean]) {
      months.add(nameMap[clean]);
    } else {
      return null;
    }
  }

  const sorted = Array.from(months).sort((a, b) => a - b);
  return sorted.length ? sorted : null;
}

function formatTargetMonthsLabel_(months) {
  return months.map(m => `${MONTH_NAMES[m]} (${String(m).padStart(2, '0')})`).join(', ');
}

function formatTargetMonthsShort_(months) {
  return months.map(m => MONTH_NAMES[m].slice(0, 3)).join('/');
}

function createFiveMinuteTrigger() {
  deleteTriggers();
  ScriptApp.newTrigger('scanDTRReportsOSA')
    .timeBased()
    .everyMinutes(5)
    .create();
  SpreadsheetApp.getActive().toast('Auto-scanner activated (every 5 minutes).', 'Triggers', 5);
}

function deleteTriggers() {
  const triggers = ScriptApp.getProjectTriggers();
  for (let i = 0; i < triggers.length; i++) {
    if (triggers[i].getHandlerFunction() === 'scanDTRReportsOSA') {
      ScriptApp.deleteTrigger(triggers[i]);
    }
  }
  SpreadsheetApp.getActive().toast('Auto-scanner deactivated.', 'Triggers', 5);
}

function scanDTRReportsOSA() {
  const lock = LockService.getScriptLock();
  if (!lock.tryLock(5000)) {
    console.log('Previous scan still running. Skipping overlapping 5-minute trigger.');
    return;
  }

  try {
    const start = Date.now();
    const ss = SpreadsheetApp.getActiveSpreadsheet();
    const sheet = ensureSheet_(ss, CONFIG.SHEET_NAME, HEADERS);

    const apiKey = PropertiesService.getScriptProperties().getProperty('GEMINI_API_KEY');
    if (!apiKey) return ss.toast('GEMINI_API_KEY missing from Script Properties.', 'Error', 10);

    const targetConfig = getTargetDateConfig_();
    const folders = getDriveFolders_();
    const existingSigs = loadExistingSignatures_(sheet);
    const files = getPendingFiles_(folders.pending);

    const tally = { processed: 0, review: 0, duplicate: 0, skipped: 0, error: 0 };

    for (let i = 0; i < files.length; i++) {
      const handled = tally.processed + tally.review + tally.duplicate + tally.skipped + tally.error;
      if (handled >= CONFIG.MAX_FILES_PER_BATCH) break;
      if (Date.now() - start >= CONFIG.RUN_TIME_BUDGET_MS) break;

      const file = files[i];
      if (!file.getMimeType().startsWith('image/')) {
        moveToSkippedFolder_(file, folders.skipped, `Non-image file (${file.getMimeType()})`);
        logOCRError_(ss, file.getName(), `Skipped non-image file: ${file.getMimeType()}`);
        tally.error++;
        continue;
      }

      const result = processSingleFile_(file, { ss, sheet, apiKey, folders, existingSigs, targetConfig });
      tally[result]++;
      Utilities.sleep(CONFIG.THROTTLE_MS);
    }

    logRun_(ss, tally, Math.round((Date.now() - start) / 1000));
    const targetLabel = `${formatTargetMonthsShort_(targetConfig.months)} ${targetConfig.year}`;
    ss.toast(
      `Scan Complete (${targetLabel}). Processed: ${tally.processed} | Review: ${tally.review} | Dups: ${tally.duplicate} | Skipped (Unlisted): ${tally.skipped} | Errors: ${tally.error}`,
      'OSA DTR Scanner',
      8
    );
  } finally {
    lock.releaseLock();
  }
}

function processSingleFile_(file, ctx) {
  try {
    const parsed = readFormOCR_(file, ctx.apiKey, ctx.targetConfig);

    // Strictly encode ONLY the 20 known last names in CONFIG.KNOWN_SURNAMES
    if (CONFIG.ONLY_KNOWN_SURNAMES && !parsed.scholarName) {
      const rawLabel = parsed.rawScholarName || 'BLANK / UNREADABLE';
      const skipMsg = `Skipped (not in KNOWN_SURNAMES): "${rawLabel}" — not encoded into ${CONFIG.SHEET_NAME}.`;
      moveToSkippedFolder_(file, ctx.folders.skipped, skipMsg);
      logOCRError_(ctx.ss, file.getName(), skipMsg);
      return 'skipped';
    }

    const needsReview = checkNeedsReview_(parsed, ctx.targetConfig);
    const rows = buildRows_(parsed, file, ctx.targetConfig);
    let added = false;

    rows.forEach(row => {
      const sig = buildRecordSignature_(row);
      if (!ctx.existingSigs.has(sig)) {
        ctx.existingSigs.add(sig);
        ctx.sheet.appendRow(row);
        added = true;
      }
    });

    const scholarFolderName = resolveScholarFolderName_(parsed.scholarName);
    if (scholarFolderName) {
      const scholarFolder = getOrCreateScholarFolder_(ctx.folders, scholarFolderName);
      safeMove_(file, scholarFolder);
    } else {
      moveToSkippedFolder_(file, ctx.folders.skipped, `Scholar last name not in list; moved to ${CONFIG.FOLDER_NAMES.SKIPPED}`);
      logOCRError_(ctx.ss, file.getName(), `Scholar last name not in list; moved to ${CONFIG.FOLDER_NAMES.SKIPPED}.`);
    }

    if (!added) return 'duplicate';
    if (needsReview || !scholarFolderName) return 'review';
    return 'processed';

  } catch (err) {
    logOCRError_(ctx.ss, file.getName(), err);
    moveToSkippedFolder_(file, ctx.folders.skipped, `OCR Error: ${String(err).slice(0, 150)}`);
    return 'error';
  }
}

function readFormOCR_(file, apiKey, targetConfig) {
  let blob = file.getBlob();
  if (!['image/jpeg', 'image/png', 'image/webp'].includes(blob.getContentType())) {
    blob = blob.getAs('image/jpeg');
  }

  const firstRaw = extractWithGemini_(blob, apiKey, buildPrompt_(targetConfig), CONFIG.PRIMARY_MODEL, {
    highResolution: true,
    thinkingLevel: 'MEDIUM'
  });
  let parsed = normalizeParsed_(firstRaw, targetConfig);

  // Automatic Pass-2 forensic re-check if messy handwriting, hours mismatch, or ":00" vs ":30" suspicion is detected
  if (CONFIG.ENABLE_MESSY_HANDWRITING_RETRY && needsHandwritingSecondPass_(parsed)) {
    try {
      Utilities.sleep(1500);
      const secondPrompt = buildHandwritingVerificationPrompt_(targetConfig, firstRaw, parsed);
      const verifyModel = CONFIG.VERIFY_MODEL || CONFIG.MODEL_PRIORITY[0];
      const secondRaw = extractWithGemini_(blob, apiKey, secondPrompt, verifyModel, {
        highResolution: true,
        thinkingLevel: 'HIGH'
      });
      const secondParsed = normalizeParsed_(secondRaw, targetConfig);

      // Keep Pass-2 result if it resolves mismatches or scores higher/equal
      if (scoreParsedQuality_(secondParsed) >= scoreParsedQuality_(parsed)) {
        parsed = secondParsed;
      }
    } catch (e) {
      console.warn('Handwriting Pass-2 verification skipped due to error:', e);
    }
  }

  return parsed;
}

function needsHandwritingSecondPass_(parsed) {
  if (!parsed) return true;
  if (!parsed.scholarName && parsed.rawScholarName) return true;
  if (!parsed.entries || parsed.entries.length === 0) return true;

  // Trigger if written overall total disagrees with sum of computed daily hours
  if (
    parsed.writtenOverallTotalDecimal !== null &&
    Math.abs(parsed.overallTotalDecimal - parsed.writtenOverallTotalDecimal) > CONFIG.HOURS_MISMATCH_TOLERANCE
  ) {
    return true;
  }

  return parsed.entries.some(e =>
    (e.timeConfidence !== null && e.timeConfidence < CONFIG.HANDWRITING_CONFIDENCE_THRESHOLD) ||
    e.invalidTimeNotes.length > 0 ||
    e.hoursMismatch ||
    (e.scheduleDigitSuspicions && e.scheduleDigitSuspicions.length > 0) ||
    (e.timeIn1 && !e.timeOut1) || (!e.timeIn1 && e.timeOut1) ||
    (e.timeIn2 && !e.timeOut2) || (!e.timeIn2 && e.timeOut2) ||
    (e.timeIn3 && !e.timeOut3) || (!e.timeIn3 && e.timeOut3)
  );
}

function scoreParsedQuality_(parsed) {
  if (!parsed || !parsed.entries) return -999;
  let score = parsed.scholarName ? 50 : 0;

  // Strongly reward agreement with handwritten overall total
  if (parsed.writtenOverallTotalDecimal !== null) {
    const overallDiff = Math.abs(parsed.overallTotalDecimal - parsed.writtenOverallTotalDecimal);
    score += overallDiff <= CONFIG.HOURS_MISMATCH_TOLERANCE ? 40 : -35;
  }

  parsed.entries.forEach(e => {
    if (e.date) score += 10;
    if (e.timeIn1 && e.timeOut1) score += 15;
    if (e.timeIn2 && e.timeOut2) score += 10;
    if (e.timeIn3 && e.timeOut3) score += 5;
    score -= e.invalidTimeNotes.length * 20;

    // Strongly reward rows whose computed Time In/Out matches the handwritten Daily Total
    if (e.writtenHoursDecimal !== null) {
      score += e.hoursMismatch ? -35 : 35;
    }

    if (e.scheduleDigitSuspicions && e.scheduleDigitSuspicions.length > 0) {
      score -= e.scheduleDigitSuspicions.length * 8;
    }

    if (e.timeConfidence !== null) {
      score += Math.round(e.timeConfidence / 10);
    }
  });
  return score;
}

/**
 * Calls Gemini API cascading strictly from MOST ADVANCED down to LOWEST in CONFIG.MODEL_PRIORITY:
 * gemini-4-hydrogen -> gemini-3.8-flash -> gemini-3.6-flash -> gemini-3.5-flash-lite -> gemini-3.1-flash-lite
 */
function extractWithGemini_(blob, apiKey, prompt, startModel, options) {
  const opts = options || {};
  const base64 = Utilities.base64Encode(blob.getBytes());

  // Build ordered cascade starting at startModel (if valid) followed by the rest of MODEL_PRIORITY
  const priorityList = Array.isArray(CONFIG.MODEL_PRIORITY) && CONFIG.MODEL_PRIORITY.length
    ? CONFIG.MODEL_PRIORITY.slice()
    : [CONFIG.PRIMARY_MODEL];

  let modelChain = priorityList;
  if (startModel) {
    const startIdx = priorityList.indexOf(startModel);
    if (startIdx >= 0) {
      modelChain = priorityList.slice(startIdx);
    } else {
      modelChain = [startModel].concat(priorityList);
    }
  }

  let lastError = 'Unknown error';

  for (let mIdx = 0; mIdx < modelChain.length; mIdx++) {
    const currentModel = modelChain[mIdx];
    let useMediaRes = opts.highResolution !== false;
    let useThinking = Boolean(opts.thinkingLevel);
    const maxAttempts = Math.max(CONFIG.OCR_RETRIES_PER_MODEL || 3, 2) + 2;

    for (let attempt = 0; attempt < maxAttempts; attempt++) {
      const generationConfig = {
        temperature: CONFIG.OCR_TEMPERATURE,
        responseMimeType: 'application/json',
        maxOutputTokens: 8192
      };

      if (useMediaRes) {
        generationConfig.mediaResolution = 'MEDIA_RESOLUTION_HIGH';
      }
      if (useThinking && opts.thinkingLevel) {
        generationConfig.thinkingConfig = { thinkingLevel: opts.thinkingLevel };
      }

      const payload = {
        contents: [{
          role: 'user',
          parts: [
            { text: prompt },
            { inline_data: { mime_type: blob.getContentType() || 'image/jpeg', data: base64 } }
          ]
        }],
        generationConfig
      };

      try {
        const endpoint = `${CONFIG.GEMINI_BASE_ENDPOINT}${currentModel}:generateContent`;
        const res = UrlFetchApp.fetch(endpoint, {
          method: 'post',
          contentType: 'application/json',
          headers: { 'x-goog-api-key': apiKey },
          payload: JSON.stringify(payload),
          muteHttpExceptions: true
        });

        const responseCode = res.getResponseCode();
        const responseText = res.getContentText();

        if (responseCode === 200) {
          const data = JSON.parse(responseText);
          if (!data.candidates || !data.candidates.length ||
              !data.candidates[0].content ||
              !data.candidates[0].content.parts ||
              !data.candidates[0].content.parts.length) {
            throw new Error(`Gemini (${currentModel}) returned no usable result: ${responseText}`);
          }
          // Skip any thought parts and extract only the final JSON text output
          const textPart = data.candidates[0].content.parts
            .filter(pt => pt.text && !pt.thought)
            .map(pt => pt.text)
            .join('');
          return JSON.parse(textPart.replace(/```json\n?|```/g, '').trim());
        }

        lastError = `[${currentModel}] API Error ${responseCode}: ${responseText}`;
        const lowerErr = responseText.toLowerCase();

        // Gracefully strip optional config fields if an older/lite model does not support them
        if (responseCode === 400 && (useMediaRes || useThinking)) {
          if (useMediaRes && (lowerErr.includes('mediaresolution') || lowerErr.includes('media_resolution'))) {
            useMediaRes = false;
            continue;
          }
          if (useThinking && lowerErr.includes('thinking')) {
            useThinking = false;
            continue;
          }
        }

        // Immediately step down to the next lower model on quota, rate limit, or model-not-found
        if (responseCode === 429 || responseCode === 404 || responseCode === 403 ||
            lowerErr.includes('quota') || lowerErr.includes('rate limit') ||
            lowerErr.includes('resource_exhausted') || lowerErr.includes('not found')) {
          if (mIdx < modelChain.length - 1) {
            console.warn(`Stepping down from ${currentModel} to ${modelChain[mIdx + 1]} (HTTP ${responseCode})`);
          }
          break;
        }

        // Transient server error (500/503/etc.): brief backoff, then step down if retries run out
        Utilities.sleep(Math.min(Math.pow(2, attempt) * 1000, 8000));
      } catch (e) {
        lastError = `[${currentModel}] ${e.toString()}`;
        Utilities.sleep(Math.min(Math.pow(2, attempt) * 1000, 8000));
      }
    }
  }

  throw new Error(`All models in priority cascade failed (${modelChain.join(' -> ')}). Last error: ${lastError}`);
}

function buildPrompt_(targetConfig) {
  const activeMonths = formatTargetMonthsLabel_(targetConfig.months);
  return `You are a forensic handwriting OCR specialist for an "OFFICE OF STUDENT AFFAIRS — Liceo Union of Non-Academic Scholars" Weekly Time Record (DTR) form.
NOTE: The image may be rotated 90, 180, or 270 degrees, slightly tilted, low-contrast, or filled with rushed/messy student handwriting. Mentally orient the page upright and inspect every single pen stroke closely before answering.

CRITICAL RULES FOR EXACT ACTUAL TIME IN & TIME OUT (HOURS TO THE LAST MINUTE):
1. NEVER ROUND TIMES. Read the EXACT handwritten hour AND the EXACT handwritten minute down to the last single minute (e.g., "7:34 AM", "10:30 AM", "11:53 AM", "12:04 PM", "1:07 PM", "4:52 PM").
   - DO NOT default or snap minutes to :00 unless both minute digits are clearly closed loops "00".
   - DO NOT guess or substitute a scholar's normal schedule. Transcribe ONLY what is literally written in ink.
2. EXTRA CARE ON ":00" VS ":30" AND HANDWRITTEN DIGIT DISAMBIGUATION:
   - Look closely at the tens-minute digit (the digit right after the colon): a handwritten "3" has an open left side with two right-facing humps/curves (often cramped in "10:30", "9:30", "7:30", "3:30"), whereas "0" is a single closed oval. NEVER misread "10:30" as "10:00"!
   - Also inspect 1 vs 7 (crossed 7), 0 vs 6 vs 8, 3 vs 5 vs 8, 4 vs 9, 2 vs 7, and exact minutes like :05, :08, :15, :30, :35, :45, :55.
   - If a scholar scratched out / crossed out a wrong time and wrote a correction beside or above it, read ONLY the final corrected time (note the correction in "handwritingNotes").
   - Handle sloppy separators (e.g., "7.34", "7;34", "7 34", "734") and convert to clean "H:MM AM/PM" using the exact digits.
   - If a scholar omitted "AM" or "PM", infer AM/PM from the column/time context (morning shifts 7:00-11:59 = AM, 12:00-12:59 = PM, afternoon shifts 1:00-6:59 = PM).
   - For every time slot, record BOTH the exact raw ink string you see (e.g., "10:30") and the clean "H:MM AM/PM" value (e.g., "10:30 AM").
   - Rate "timeConfidence" from 0 to 100 for each row based on legibility of the handwritten digits.
3. READ EVERY POPULATED ROW (skip completely empty rows) — INCLUDE rows EVEN IF the "Signature of Supervisor" column is blank/unsigned:
   - Date (MM-DD-YYYY): read the handwritten date on the paper (target period is ${activeMonths}, year ${targetConfig.year}).
   - Up to 3 pairs of Time In and Time Out per row. Leave "" if empty.
   - ALSO transcribe the handwritten "Total No. of Hours" cell for each row into "writtenDailyHours" (e.g., "4 hrs", "5 hrs & 30 mins") and the bottom total into "writtenOverallTotal" (e.g., "27 hrs").
   - SELF-CHECK BEFORE OUTPUTTING JSON: Mentally compute the total duration of your read Time In/Out pairs for each row and compare it against "writtenDailyHours". If they disagree (for example, your read gives 4.5 hrs while the paper says "4 hrs", or 6.0 hrs while the paper says "5 hrs & 30 mins"), RE-ZOOM on the handwritten minute digits in that row (especially checking 0 vs 3, e.g. 10:00 vs 10:30) and verify what is actually written in ink!
   - supervisorSigned: true if there is a signature, initial, or mark in that row's supervisor signature cell; else false.
4. HEADER & FOOTER:
   - Read "Name", "Area of Assignment", "(Week Period Covered)", "TARDY", "ABSENT", and "Checked by".
   - NAME RULE (LAST NAME ONLY): Papers use scholars' LAST NAMES from KNOWN SURNAMES below.
     * Put the exact handwritten letters in scholarName.raw.
     * Even if handwriting is cursive, cramped, or messy, carefully compare letter shapes against KNOWN SURNAMES and put the exact matching uppercase surname in scholarName.normalized.
     * If the handwritten name clearly belongs to someone NOT in KNOWN SURNAMES, set scholarName.normalized to "" (do NOT force an unrelated name into the list).

KNOWN SURNAMES: ${CONFIG.KNOWN_SURNAMES.join(', ')}
KNOWN AREAS: ${CONFIG.KNOWN_AREAS.join(', ')}

Return strictly this JSON structure:
{
  "isOsaDtrForm": true,
  "scholarName": {"raw": "", "normalized": "", "confidence": 0},
  "areaOfAssignment": {"raw": "", "normalized": "", "confidence": 0},
  "weekPeriodCovered": {"raw": "", "normalized": "", "confidence": 0},
  "entries": [
    {
      "date": "MM-DD-YYYY",
      "rawTimeIn1": "",
      "timeIn1": "",
      "rawTimeOut1": "",
      "timeOut1": "",
      "rawTimeIn2": "",
      "timeIn2": "",
      "rawTimeOut2": "",
      "timeOut2": "",
      "rawTimeIn3": "",
      "timeIn3": "",
      "rawTimeOut3": "",
      "timeOut3": "",
      "writtenDailyHours": "",
      "timeConfidence": 100,
      "handwritingNotes": "",
      "supervisorSigned": false
    }
  ],
  "writtenOverallTotal": "",
  "tardy": "",
  "absent": "",
  "checkedBy": ""
}`;
}

function buildHandwritingVerificationPrompt_(targetConfig, firstRaw, firstParsed) {
  const basePrompt = buildPrompt_(targetConfig);
  const flaggedRows = (firstParsed.entries || [])
    .map((e, idx) => {
      const issues = [];
      if (e.hoursMismatch) {
        issues.push(
          `MATH MISMATCH: First pass read times giving ${e.totalHoursDecimal.toFixed(2)} hrs, ` +
          `but handwritten Total No. of Hours says "${e.writtenDailyHours}" (${e.writtenHoursDecimal.toFixed(2)} hrs). ` +
          `Re-inspect every digit in Time In/Out carefully (especially ":00" vs ":30" / "0" vs "3")!`
        );
      }
      if (e.scheduleDigitSuspicions && e.scheduleDigitSuspicions.length) {
        issues.push(e.scheduleDigitSuspicions.join('; '));
      }
      if (e.timeConfidence !== null && e.timeConfidence < CONFIG.HANDWRITING_CONFIDENCE_THRESHOLD) {
        issues.push(`low confidence (${e.timeConfidence})`);
      }
      if (e.invalidTimeNotes.length) issues.push(e.invalidTimeNotes.join(', '));
      if ((e.timeIn1 && !e.timeOut1) || (!e.timeIn1 && e.timeOut1)) issues.push('incomplete Shift 1');
      if ((e.timeIn2 && !e.timeOut2) || (!e.timeIn2 && e.timeOut2)) issues.push('incomplete Shift 2');
      if ((e.timeIn3 && !e.timeOut3) || (!e.timeIn3 && e.timeOut3)) issues.push('incomplete Shift 3');
      return issues.length ? `Row ${idx + 1} (${e.date || e.rawDate || 'no date'}): ${issues.join(' | ')}` : '';
    })
    .filter(Boolean);

  if (
    firstParsed.writtenOverallTotalDecimal !== null &&
    Math.abs(firstParsed.overallTotalDecimal - firstParsed.writtenOverallTotalDecimal) > CONFIG.HOURS_MISMATCH_TOLERANCE
  ) {
    flaggedRows.push(
      `OVERALL TOTAL MISMATCH: Computed sum is ${firstParsed.overallTotalDecimal.toFixed(2)} hrs vs handwritten overall total "${firstParsed.writtenOverallTotal}" (${firstParsed.writtenOverallTotalDecimal.toFixed(2)} hrs).`
    );
  }

  return `${basePrompt}

SECOND-PASS FORENSIC HANDWRITING VERIFICATION:
The first OCR pass produced suspected digit misreads or hours mismatches on this image:
${flaggedRows.length ? flaggedRows.join('\n') : 'Name or time entries were unclear or missing.'}

First-pass raw JSON for reference (DO NOT blindly copy errors — re-read the actual pixels of the image stroke by stroke, digit by digit, down to the exact minute):
${JSON.stringify(firstRaw)}

IMPORTANT: Only change a time if the actual handwritten ink strokes support the correction (for example, a cramped "3" misread as "0" in "10:30"). Never fabricate a time that contradicts clear ink. Return the corrected complete JSON in the exact same schema.`;
}

/**
 * Parses handwritten hours strings like "4 hrs", "5 hrs & 30 mins", "6h 30m", "4.5" into decimal hours.
 * Used ONLY for OCR math verification (never replaces Time In/Out calculation).
 */
function parseWrittenHoursText_(raw) {
  if (raw === null || raw === undefined) return null;
  const s = String(raw).trim().toLowerCase();
  if (!s || s === '-' || s === '--' || s === 'n/a') return null;

  // e.g. "5 hrs & 30 mins", "4 hrs", "6 hours 30 min", "4.5 hrs"
  let m = s.match(/(\d+(?:\.\d+)?)\s*(?:hrs?|hours?|h)\b(?:\s*(?:&|and|\+|,)?\s*(\d+)\s*(?:mins?|minutes?|m)\b)?/);
  if (m) {
    const hrs = parseFloat(m[1]);
    const mins = m[2] ? parseInt(m[2], 10) : 0;
    if (!isNaN(hrs) && !isNaN(mins) && mins >= 0 && mins < 60) {
      return roundHoursExact_(hrs + mins / 60);
    }
  }

  // e.g. "30 mins"
  m = s.match(/^(\d+)\s*(?:mins?|minutes?|m)\b/);
  if (m) {
    const mins = parseInt(m[1], 10);
    return isNaN(mins) ? null : roundHoursExact_(mins / 60);
  }

  // e.g. "5:30"
  m = s.match(/^(\d{1,2}):(\d{2})$/);
  if (m) {
    const hrs = parseInt(m[1], 10);
    const mins = parseInt(m[2], 10);
    if (!isNaN(hrs) && !isNaN(mins) && mins < 60) {
      return roundHoursExact_(hrs + mins / 60);
    }
  }

  // Plain decimal number e.g. "4" or "5.5"
  m = s.match(/^(\d+(?:\.\d+)?)$/);
  if (m) {
    const num = parseFloat(m[1]);
    return isNaN(num) ? null : roundHoursExact_(num);
  }

  return null;
}

/**
 * Flags classic ":00" vs ":30" (0 vs 3) digit-confusion suspicions against SCHOLAR_SCHEDULES
 * strictly to trigger a Pass-2 pixel re-read (NEVER auto-overwrites actual logged times).
 */
function getScheduleDigitSuspicions_(scholarName, normalizedDate, shiftPairs) {
  const warnings = [];
  if (!scholarName || !normalizedDate || !SCHOLAR_SCHEDULES[scholarName]) return warnings;

  const dateInfo = parseSheetDate_(normalizedDate);
  if (!dateInfo) return warnings;

  const dayShifts = SCHOLAR_SCHEDULES[scholarName].days[dateInfo.dayName];
  if (!dayShifts || !dayShifts.length) return warnings;

  shiftPairs.forEach((pair, idx) => {
    const sched = dayShifts[idx];
    if (!sched) return;

    const checks = [
      { label: `Shift ${idx + 1} Time In`, ocr: pair.inMins, ocrText: pair.timeIn, schedText: sched.start },
      { label: `Shift ${idx + 1} Time Out`, ocr: pair.outMins, ocrText: pair.timeOut, schedText: sched.end }
    ];

    checks.forEach(c => {
      const schedMins = parseTimeToMinutes_(c.schedText);
      if (c.ocr === null || schedMins === null) return;

      const ocrHour = Math.floor(c.ocr / 60);
      const ocrMin = c.ocr % 60;
      const schedHour = Math.floor(schedMins / 60);
      const schedMin = schedMins % 60;

      // Same hour, and one is :00 while the other is :30 (classic 0 vs 3 handwriting confusion)
      if (ocrHour === schedHour && ((ocrMin === 0 && schedMin === 30) || (ocrMin === 30 && schedMin === 0))) {
        warnings.push(
          `${c.label} read as "${c.ocrText}" (same hour as usual ${c.schedText} — visually verify digit "0" vs "3" in ink)`
        );
      }
    });
  });

  return warnings;
}

function normalizeParsed_(p, targetConfig) {
  if (!p) throw new Error('Empty Gemini result. File may still be uploading or corrupted.');
  const getVal = f => (f && typeof f === 'object' ? String(f.normalized || f.raw || '').trim() : String(f || '').trim());

  const rawNameField = (p.scholarName && typeof p.scholarName === 'object')
    ? String(p.scholarName.raw || p.scholarName.normalized || '').trim()
    : String(p.scholarName || '').trim();
  const normalizedNameCandidate = getVal(p.scholarName);
  const matchedSurname = matchKnownSurname_(normalizedNameCandidate) || matchKnownSurname_(rawNameField);

  const rawArea = getVal(p.areaOfAssignment);
  const weekPeriod = getVal(p.weekPeriodCovered);
  const finalScholarName = CONFIG.ONLY_KNOWN_SURNAMES
    ? matchedSurname
    : (matchedSurname || normalizeScholarName_(normalizedNameCandidate));

  const rawEntries = Array.isArray(p.entries) ? p.entries : [];
  const entries = rawEntries
    .filter(e => e && (
      e.date ||
      e.timeIn1 || e.timeOut1 || e.rawTimeIn1 || e.rawTimeOut1 ||
      e.timeIn2 || e.timeOut2 || e.rawTimeIn2 || e.rawTimeOut2 ||
      e.timeIn3 || e.timeOut3 || e.rawTimeIn3 || e.rawTimeOut3
    ))
    .map(e => {
      const normalizedDate = enforceTargetMonthYear_(e.date, targetConfig);

      const s1 = normalizeShiftPair_(e.timeIn1 || e.rawTimeIn1, e.timeOut1 || e.rawTimeOut1, 1);
      const s2 = normalizeShiftPair_(e.timeIn2 || e.rawTimeIn2, e.timeOut2 || e.rawTimeOut2, 2, s1.outMins);
      const s3 = normalizeShiftPair_(e.timeIn3 || e.rawTimeIn3, e.timeOut3 || e.rawTimeOut3, 3, s2.outMins !== null ? s2.outMins : s1.outMins);

      const invalidTimeNotes = []
        .concat(s1.warnings)
        .concat(s2.warnings)
        .concat(s3.warnings);

      // Compute exact actual duty hours down to the last minute strictly from Time In / Time Out
      const computed = calculateDutyHoursDetailed_([
        [s1.timeIn, s1.timeOut],
        [s2.timeIn, s2.timeOut],
        [s3.timeIn, s3.timeOut]
      ], CONFIG.USE_DUTY_WINDOWS);

      const finalDecimalHrs = computed.hours !== null ? computed.hours : 0;
      const writtenDailyHours = String(e.writtenDailyHours || '').trim();
      const writtenHoursDecimal = parseWrittenHoursText_(writtenDailyHours);
      const hoursMismatch = (
        writtenHoursDecimal !== null &&
        Math.abs(finalDecimalHrs - writtenHoursDecimal) > CONFIG.HOURS_MISMATCH_TOLERANCE
      );

      const scheduleDigitSuspicions = getScheduleDigitSuspicions_(finalScholarName, normalizedDate, [s1, s2, s3]);

      const confNum = (e.timeConfidence !== undefined && e.timeConfidence !== null && e.timeConfidence !== '')
        ? Number(e.timeConfidence)
        : null;

      return {
        rawDate: String(e.date || '').trim(),
        date: normalizedDate,
        timeIn1: s1.timeIn,
        timeOut1: s1.timeOut,
        timeIn2: s2.timeIn,
        timeOut2: s2.timeOut,
        timeIn3: s3.timeIn,
        timeOut3: s3.timeOut,
        writtenDailyHours,
        writtenHoursDecimal,
        hoursMismatch,
        scheduleDigitSuspicions,
        totalMinutes: computed.minutes || 0,
        totalHoursDecimal: finalDecimalHrs,
        timeConfidence: isNaN(confNum) ? null : confNum,
        handwritingNotes: String(e.handwritingNotes || '').trim(),
        invalidTimeNotes,
        supervisorSigned: e.supervisorSigned === true
      };
    });

  // Exact weekly total from exact minutes / Daily Hours (Numeric)
  const weeklyNumericTotal = roundHoursExact_(
    entries.reduce((sum, entry) => sum + (entry.totalHoursDecimal || 0), 0)
  );

  const writtenOverallTotal = String(p.writtenOverallTotal || '').trim();
  const writtenOverallTotalDecimal = parseWrittenHoursText_(writtenOverallTotal);

  return {
    isOsaDtrForm: p.isOsaDtrForm !== false,
    rawScholarName: rawNameField,
    scholarName: finalScholarName,
    areaOfAssignment: normalizeArea_(rawArea),
    weekPeriodCovered: weekPeriod,
    entries,
    overallTotalDecimal: weeklyNumericTotal,
    writtenOverallTotal,
    writtenOverallTotalDecimal,
    tardy: String(p.tardy || '').trim(),
    absent: String(p.absent || '').trim(),
    checkedBy: String(p.checkedBy || '').trim().toUpperCase()
  };
}

/**
 * Matches any raw or normalized name strictly against CONFIG.KNOWN_SURNAMES:
 * 1) Exact match
 * 2) Known handwriting misread dictionary
 * 3) OCR digit-to-letter cleanup (0->O, 1->I/L, 5->S, 8->B, 4->A, 3->E, 6->G)
 * 4) Safe Levenshtein fuzzy match (unique best match only, so unlisted names still get skipped)
 */
function matchKnownSurname_(val) {
  if (!val) return '';
  const cleaned = String(val).trim().replace(/\s+/g, ' ').toUpperCase();
  if (!cleaned || cleaned === 'UNKNOWN') return '';

  const exactOrDict = candidate => {
    if (!candidate) return '';
    if (CONFIG.KNOWN_SURNAMES.includes(candidate)) return candidate;
    for (const official in HANDWRITING_MISREADS.surnames) {
      if (HANDWRITING_MISREADS.surnames[official].some(v => v.toUpperCase() === candidate)) {
        return official;
      }
    }
    return '';
  };

  const deOcr = s => s
    .replace(/0/g, 'O')
    .replace(/1/g, 'I')
    .replace(/3/g, 'E')
    .replace(/4/g, 'A')
    .replace(/5/g, 'S')
    .replace(/6/g, 'G')
    .replace(/8/g, 'B')
    .replace(/[^A-Z]/g, '');

  const fuzzyMatchToken = token => {
    const cleanTok = deOcr(token);
    if (cleanTok.length < 3) return '';

    const hit = exactOrDict(cleanTok);
    if (hit) return hit;

    let best = '';
    let bestDist = 99;
    let secondBestDist = 99;

    for (let i = 0; i < CONFIG.KNOWN_SURNAMES.length; i++) {
      const surname = CONFIG.KNOWN_SURNAMES[i];
      const maxDist = surname.length <= 5 ? 1 : 2;
      const dist = levenshteinDistance_(cleanTok, surname);
      const maxLen = Math.max(cleanTok.length, surname.length);
      const similarity = 1 - (dist / maxLen);

      if (dist <= maxDist && similarity >= 0.70) {
        if (dist < bestDist) {
          secondBestDist = bestDist;
          bestDist = dist;
          best = surname;
        } else if (dist < secondBestDist) {
          secondBestDist = dist;
        }
      }
    }

    // Accept only a clear unique match (never ambiguous ties)
    return (best && bestDist < secondBestDist) ? best : '';
  };

  const candidates = [cleaned, cleaned.split(',')[0].trim()]
    .concat(cleaned.replace(/[^A-Z0-9\s]/g, ' ').split(/\s+/))
    .filter(Boolean);

  for (let i = 0; i < candidates.length; i++) {
    const hit = exactOrDict(candidates[i]);
    if (hit) return hit;
  }

  for (let i = 0; i < candidates.length; i++) {
    const fuzzy = fuzzyMatchToken(candidates[i]);
    if (fuzzy) return fuzzy;
  }

  return '';
}

function levenshteinDistance_(a, b) {
  const m = a.length;
  const n = b.length;
  if (m === 0) return n;
  if (n === 0) return m;

  const dp = new Array(n + 1);
  for (let j = 0; j <= n; j++) dp[j] = j;

  for (let i = 1; i <= m; i++) {
    let prev = dp[0];
    dp[0] = i;
    for (let j = 1; j <= n; j++) {
      const temp = dp[j];
      const cost = a[i - 1] === b[j - 1] ? 0 : 1;
      dp[j] = Math.min(dp[j] + 1, dp[j - 1] + 1, prev + cost);
      prev = temp;
    }
  }
  return dp[n];
}

function normalizeScholarName_(val) {
  const matched = matchKnownSurname_(val);
  if (matched) return matched;
  if (CONFIG.ONLY_KNOWN_SURNAMES) return '';

  const cleaned = String(val || '').trim().replace(/\s+/g, ' ').toUpperCase();
  return (!cleaned || cleaned === 'UNKNOWN') ? '' : cleaned.split(',')[0].trim();
}

function resolveScholarFolderName_(scholarName) {
  const matched = matchKnownSurname_(scholarName);
  if (matched) return matched;
  if (CONFIG.ONLY_KNOWN_SURNAMES) return '';

  const cleaned = String(scholarName || '').trim().toUpperCase();
  if (!cleaned || cleaned === 'UNKNOWN') return '';
  return cleaned.split(',')[0].replace(/[\\/:*?"<>|]/g, '').trim();
}

function normalizeArea_(val) {
  if (!val) return '';
  const cleaned = String(val).trim().replace(/\s+/g, ' ');
  const up = cleaned.toUpperCase();

  if (
    up.includes('CHECKER') ||
    HANDWRITING_MISREADS.areas['Checkers'].some(v => v.toUpperCase() === up)
  ) {
    return 'Checkers';
  }

  return cleaned;
}

/**
 * Formats minutes since midnight into exact "H:MM AM/PM" down to the single minute.
 */
function formatMinutesToTime_(totalMins) {
  if (totalMins === null || totalMins === undefined || isNaN(totalMins)) return '';
  const normalized = ((Math.round(totalMins) % 1440) + 1440) % 1440;
  const h24 = Math.floor(normalized / 60);
  const mins = normalized % 60;
  const meridiem = h24 >= 12 ? 'PM' : 'AM';
  const h12 = h24 % 12 === 0 ? 12 : h24 % 12;
  return `${h12}:${String(mins).padStart(2, '0')} ${meridiem}`;
}

/**
 * Parses messy handwritten/OCR time strings down to the exact minute.
 * Supports: "7:34 AM", "7;34am", "7.34 a.m.", "7 34", "0734", "13:05", "12:03pm", "12nn", "5:02 p".
 * Returns { hours, mins, explicitMeridiem, totalMins } or null.
 */
function parseTimeComponents_(val, defaultHint) {
  if (val === null || val === undefined) return null;
  let s = String(val).trim().toUpperCase();
  if (!s || s === '-' || s === '--' || s === 'N/A' || s === 'ABSENT') return null;

  // Clean messy handwriting artifacts and punctuation
  s = s
    .replace(/A\.?\s*M\.?/g, ' AM')
    .replace(/P\.?\s*M\.?/g, ' PM')
    .replace(/\bNOON\b|\bNN\b/g, ' PM')
    .replace(/[;,]/g, ':')
    .replace(/\.(?=\d{2}\b)/g, ':')
    .replace(/\s*:\s*/g, ':')
    .replace(/\s+/g, ' ')
    .trim();

  // Fix occasional letter O typed/read instead of zero in digit slots (e.g. "12:O5" -> "12:05")
  s = s.replace(/(^|\D)O(?=\d)/g, '$10').replace(/(?<=:\d)O\b/g, '0').replace(/:OO\b/g, ':00');

  let hours = null;
  let mins = 0;
  let meridiem = '';

  // Pattern 1: H:MM [AM|PM|A|P] or H [AM|PM] or H MM [AM|PM]
  let m = s.match(/^(\d{1,2})(?:(?::|\s+)(\d{1,2}))?\s*(AM|PM|A|P)?$/);
  if (m) {
    hours = parseInt(m[1], 10);
    mins = m[2] !== undefined ? parseInt(m[2], 10) : 0;
    meridiem = m[3] || '';
  } else {
    // Pattern 2: Compact 3-4 digits without colon (e.g., "734 AM", "0734", "1205PM")
    m = s.match(/^(\d{3,4})\s*(AM|PM|A|P)?$/);
    if (m) {
      const digits = m[1];
      hours = parseInt(digits.slice(0, digits.length - 2), 10);
      mins = parseInt(digits.slice(-2), 10);
      meridiem = m[2] || '';
    } else {
      return null;
    }
  }

  if (meridiem === 'A') meridiem = 'AM';
  if (meridiem === 'P') meridiem = 'PM';

  if (isNaN(hours) || isNaN(mins) || mins < 0 || mins > 59 || hours < 0 || hours > 23) {
    return null;
  }

  let h24 = hours;
  if (meridiem) {
    if (hours < 1 || hours > 12) return null;
    if (meridiem === 'AM') {
      h24 = hours === 12 ? 0 : hours;
    } else {
      h24 = hours === 12 ? 12 : hours + 12;
    }
  } else if (hours <= 12) {
    // No AM/PM written: infer smartly using hint or standard school duty hours (7:00 AM - 6:59 PM)
    if (hours === 12) {
      h24 = 12; // 12:xx on daytime DTR is noon/PM
    } else if (defaultHint === 'PM' && hours >= 1 && hours <= 9) {
      h24 = hours + 12;
    } else if (hours >= 1 && hours <= 6) {
      h24 = hours + 12; // 1:00 - 6:59 without meridiem is PM
    } else {
      h24 = hours; // 7:00 - 11:59 without meridiem is AM
    }
  }

  return {
    hours: h24,
    mins,
    explicitMeridiem: Boolean(meridiem),
    totalMins: h24 * 60 + mins
  };
}

function parseTimeToMinutes_(val) {
  const parsed = parseTimeComponents_(val);
  return parsed ? parsed.totalMins : null;
}

function normalizeTime_(val, defaultHint) {
  if (!val) return '';
  const raw = String(val).trim();
  if (!raw) return '';
  if (raw.toUpperCase().includes('ABSENT')) return 'ABSENT';
  const parsed = parseTimeComponents_(raw, defaultHint);
  return parsed ? formatMinutesToTime_(parsed.totalMins) : raw.toUpperCase();
}

/**
 * Normalizes an In/Out shift pair with exact minute preservation and smart AM/PM resolution
 * (e.g., if Shift 2 starts after 12:00 PM or Time Out is numerically after Time In without AM/PM).
 */
function normalizeShiftPair_(rawIn, rawOut, shiftIndex, prevShiftOutMins) {
  const warnings = [];
  const inStr = String(rawIn || '').trim();
  const outStr = String(rawOut || '').trim();

  if (!inStr && !outStr) {
    return { timeIn: '', timeOut: '', inMins: null, outMins: null, warnings };
  }

  if (inStr.toUpperCase().includes('ABSENT')) {
    return { timeIn: 'ABSENT', timeOut: '', inMins: null, outMins: null, warnings };
  }

  const hintIn = (shiftIndex >= 2 && prevShiftOutMins !== null && prevShiftOutMins >= 11 * 60) ? 'PM' : '';
  const parsedIn = inStr ? parseTimeComponents_(inStr, hintIn) : null;

  let inMins = parsedIn ? parsedIn.totalMins : null;
  if (parsedIn && !parsedIn.explicitMeridiem && prevShiftOutMins !== null && inMins < prevShiftOutMins && inMins + 720 <= 22 * 60) {
    inMins += 720;
  }

  const hintOut = (inMins !== null && inMins >= 12 * 60) ? 'PM' : hintIn;
  const parsedOut = outStr ? parseTimeComponents_(outStr, hintOut) : null;

  let outMins = parsedOut ? parsedOut.totalMins : null;
  if (parsedOut && !parsedOut.explicitMeridiem && inMins !== null && outMins <= inMins && outMins + 720 <= 22 * 60) {
    outMins += 720;
  }

  if (inStr && !parsedIn) {
    warnings.push(`Unreadable Shift ${shiftIndex} Time In ("${inStr}")`);
  }
  if (outStr && !parsedOut) {
    warnings.push(`Unreadable Shift ${shiftIndex} Time Out ("${outStr}")`);
  }
  if (inMins !== null && outMins !== null && outMins <= inMins) {
    warnings.push(`Shift ${shiftIndex} Time Out (${formatMinutesToTime_(outMins)}) is not after Time In (${formatMinutesToTime_(inMins)})`);
  }

  return {
    timeIn: inMins !== null ? formatMinutesToTime_(inMins) : inStr.toUpperCase(),
    timeOut: outMins !== null ? formatMinutesToTime_(outMins) : outStr.toUpperCase(),
    inMins,
    outMins,
    warnings
  };
}

/**
 * Preserves 4-decimal precision internally so weekly sums never lose even 1 minute to daily rounding.
 * Sheets cells are formatted as "0.00" for clean display while keeping exact minute accuracy.
 */
function roundHoursExact_(hrs) {
  return Math.round(hrs * 10000) / 10000;
}

function calculateDutyHoursDetailed_(shifts, useDutyWindows) {
  const validShifts = [];
  shifts.forEach(([tIn, tOut]) => {
    const start = parseTimeToMinutes_(tIn);
    const end = parseTimeToMinutes_(tOut);
    if (start !== null && end !== null && end > start) {
      validShifts.push([start, end]);
    }
  });

  if (validShifts.length === 0) return { minutes: 0, hours: null };

  let intervals = validShifts;

  if (useDutyWindows) {
    const windows = CONFIG.DUTY_WINDOWS
      .map(w => ({ start: parseTimeToMinutes_(w.start), end: parseTimeToMinutes_(w.end) }))
      .filter(w => w.start !== null && w.end !== null && w.end > w.start);

    const clipped = [];
    validShifts.forEach(([sStart, sEnd]) => {
      windows.forEach(w => {
        const overlapStart = Math.max(sStart, w.start);
        const overlapEnd = Math.min(sEnd, w.end);
        if (overlapEnd > overlapStart) {
          clipped.push([overlapStart, overlapEnd]);
        }
      });
    });

    if (clipped.length === 0) return { minutes: 0, hours: 0 };
    intervals = clipped;
  }

  intervals.sort((a, b) => a[0] - b[0]);
  const merged = [intervals[0].slice()];
  for (let i = 1; i < intervals.length; i++) {
    const last = merged[merged.length - 1];
    if (intervals[i][0] <= last[1]) {
      last[1] = Math.max(last[1], intervals[i][1]);
    } else {
      merged.push(intervals[i].slice());
    }
  }

  const totalMinutes = merged.reduce((sum, [s, e]) => sum + (e - s), 0);
  return {
    minutes: totalMinutes,
    hours: roundHoursExact_(totalMinutes / 60)
  };
}

function calculateDutyHours_(shifts) {
  return calculateDutyHoursDetailed_(shifts, CONFIG.USE_DUTY_WINDOWS).hours;
}

function getScheduledDayHours_(shiftObjects) {
  if (!shiftObjects || !shiftObjects.length) return 0;
  const pairs = shiftObjects.map(s => [s.start, s.end]);
  const hrs = calculateDutyHours_(pairs);
  return hrs !== null ? hrs : 0;
}

function formatShiftSummary_(shiftObjects) {
  if (!shiftObjects || !shiftObjects.length) return 'Unscheduled / Off-Day';
  return shiftObjects.map(s => `${s.start}-${s.end} (${s.campus} ${s.area})`).join(' | ');
}

function enforceTargetMonthYear_(val, targetConfig) {
  if (!val) return '';
  const s = String(val).trim().replace(/[\/\\.,]/g, '-');

  let month = null;
  let day = null;
  let parsedYear = null;

  let m = s.match(/^(\d{1,2})-(\d{1,2})-(\d{2,4})$/);
  if (m) {
    month = parseInt(m[1], 10);
    day = m[2].padStart(2, '0');
    parsedYear = m[3].length === 2 ? parseInt(`20${m[3]}`, 10) : parseInt(m[3], 10);
  } else {
    m = s.match(/^(\d{1,2})-(\d{1,2})$/);
    if (m) {
      month = parseInt(m[1], 10);
      day = m[2].padStart(2, '0');
    }
  }

  if (targetConfig.months.includes(month) && (!parsedYear || parsedYear === targetConfig.year)) {
    const formattedMonth = String(month).padStart(2, '0');
    return `${formattedMonth}-${day}-${targetConfig.year}`;
  }

  return '';
}

function buildRows_(parsed, file, targetConfig) {
  const reviewReason = checkNeedsReview_(parsed, targetConfig);
  const status = reviewReason ? `NEEDS REVIEW: ${reviewReason}` : 'PASSED';
  const timestamp = new Date();
  const fileLinkFormula = `=HYPERLINK("${file.getUrl()}", "${file.getName().replace(/"/g, '""')}")`;

  const entriesToWrite = parsed.entries.length > 0
    ? parsed.entries
    : [{
        rawDate: '', date: '',
        timeIn1: '', timeOut1: '', timeIn2: '', timeOut2: '', timeIn3: '', timeOut3: '',
        writtenDailyHours: '', totalHoursDecimal: 0, supervisorSigned: false
      }];

  return entriesToWrite.map(entry => {
    const r = [];
    r[COLUMNS.TIMESTAMP] = timestamp;
    r[COLUMNS.SCHOLAR_NAME] = parsed.scholarName; // Official last name only
    r[COLUMNS.AREA] = parsed.areaOfAssignment || 'UNKNOWN';
    r[COLUMNS.WEEK_PERIOD] = parsed.weekPeriodCovered;
    r[COLUMNS.DATE] = entry.date || entry.rawDate || '';
    r[COLUMNS.TIME_IN_1] = entry.timeIn1;
    r[COLUMNS.TIME_OUT_1] = entry.timeOut1;
    r[COLUMNS.TIME_IN_2] = entry.timeIn2;
    r[COLUMNS.TIME_OUT_2] = entry.timeOut2;
    r[COLUMNS.TIME_IN_3] = entry.timeIn3;
    r[COLUMNS.TIME_OUT_3] = entry.timeOut3;
    r[COLUMNS.DAILY_HOURS_TEXT] = entry.writtenDailyHours || ''; // For visual audit only; ignored in numeric totals
    r[COLUMNS.DAILY_HOURS_NUM] = entry.totalHoursDecimal;
    r[COLUMNS.SUPERVISOR_SIGNED] = entry.supervisorSigned ? 'Yes' : 'No';
    r[COLUMNS.OVERALL_TOTAL_HOURS] = parsed.overallTotalDecimal; // Sum of Daily Hours (Numeric)
    r[COLUMNS.TARDY] = parsed.tardy;
    r[COLUMNS.ABSENT] = parsed.absent;
    r[COLUMNS.CHECKED_BY] = parsed.checkedBy;
    r[COLUMNS.FILE_NAME] = fileLinkFormula;
    r[COLUMNS.STATUS] = status;
    return r;
  });
}

function buildRecordSignature_(row) {
  const keyFields = [
    matchKnownSurname_(row[COLUMNS.SCHOLAR_NAME]) || row[COLUMNS.SCHOLAR_NAME],
    row[COLUMNS.DATE],
    row[COLUMNS.TIME_IN_1],
    row[COLUMNS.TIME_OUT_1],
    row[COLUMNS.TIME_IN_2],
    row[COLUMNS.TIME_OUT_2],
    row[COLUMNS.TIME_IN_3],
    row[COLUMNS.TIME_OUT_3]
  ];
  return keyFields.map(x => String(x || '').trim().toLowerCase()).join('|');
}

function loadExistingSignatures_(sheet) {
  const set = new Set();
  const lr = sheet.getLastRow();
  if (lr > 1) {
    const data = sheet.getRange(2, 1, lr - 1, HEADERS.length).getValues();
    data.forEach(row => set.add(buildRecordSignature_(row)));
  }
  return set;
}

function checkNeedsReview_(parsed, targetConfig) {
  const cfg = targetConfig || getTargetDateConfig_();
  const reasons = [];

  if (parsed.isOsaDtrForm === false) reasons.push('NOT OSA DTR FORM');
  if (!parsed.scholarName) reasons.push('Scholar last name not in KNOWN_SURNAMES');
  if (!parsed.areaOfAssignment) {
    reasons.push('Area of Assignment missing');
  } else if (parsed.areaOfAssignment !== 'Checkers') {
    reasons.push(`Area is not Checkers (${parsed.areaOfAssignment})`);
  }

  if (!parsed.entries || parsed.entries.length === 0) {
    reasons.push('No time entries found');
    return reasons.join('; ');
  }

  parsed.entries.forEach((entry, idx) => {
    const rowLabel = `Row ${idx + 1}`;
    if (!entry.date) {
      reasons.push(`${rowLabel}: Date outside ${formatTargetMonthsShort_(cfg.months)} ${cfg.year} or missing`);
    }
    if ((entry.timeIn1 && !entry.timeOut1) || (!entry.timeIn1 && entry.timeOut1)) {
      reasons.push(`${rowLabel}: Incomplete Shift 1 Time In/Out`);
    }
    if ((entry.timeIn2 && !entry.timeOut2) || (!entry.timeIn2 && entry.timeOut2)) {
      reasons.push(`${rowLabel}: Incomplete Shift 2 Time In/Out`);
    }
    if ((entry.timeIn3 && !entry.timeOut3) || (!entry.timeIn3 && entry.timeOut3)) {
      reasons.push(`${rowLabel}: Incomplete Shift 3 Time In/Out`);
    }
    if (entry.invalidTimeNotes && entry.invalidTimeNotes.length > 0) {
      reasons.push(`${rowLabel}: ${entry.invalidTimeNotes.join(', ')}`);
    }
    if (entry.hoursMismatch) {
      reasons.push(
        `${rowLabel}: Computed ${entry.totalHoursDecimal.toFixed(2)}h vs written "${entry.writtenDailyHours}" (${entry.writtenHoursDecimal.toFixed(2)}h) — check Time In/Out digits`
      );
    }
    if (entry.timeConfidence !== null && entry.timeConfidence < CONFIG.HANDWRITING_CONFIDENCE_THRESHOLD) {
      const note = entry.handwritingNotes ? ` (${entry.handwritingNotes})` : '';
      reasons.push(`${rowLabel}: Messy/low-confidence handwriting (${entry.timeConfidence}%)${note}`);
    }
    if (CONFIG.REQUIRE_SUPERVISOR_SIGNATURE && !entry.supervisorSigned) {
      reasons.push(`${rowLabel} (${entry.date || entry.rawDate || 'no date'}): Missing supervisor signature`);
    }
  });

  if (
    parsed.writtenOverallTotalDecimal !== null &&
    Math.abs(parsed.overallTotalDecimal - parsed.writtenOverallTotalDecimal) > CONFIG.HOURS_MISMATCH_TOLERANCE
  ) {
    reasons.push(
      `Overall Total mismatch: computed ${parsed.overallTotalDecimal.toFixed(2)}h vs written "${parsed.writtenOverallTotal}"`
    );
  }

  return reasons.length ? reasons.join('; ') : '';
}

function getOrCreateFolder_(parentFolder, name) {
  const iter = parentFolder.getFoldersByName(name);
  return iter.hasNext() ? iter.next() : parentFolder.createFolder(name);
}

function getDriveFolders_() {
  const root = getOrCreateFolder_(DriveApp.getRootFolder(), CONFIG.FOLDER_NAMES.ROOT);
  const pending = getOrCreateFolder_(root, CONFIG.FOLDER_NAMES.PENDING);
  const skipped = getOrCreateFolder_(root, CONFIG.FOLDER_NAMES.SKIPPED);
  const scholarFolders = {};

  CONFIG.KNOWN_SURNAMES.forEach(surname => {
    const cleanName = surname.trim().toUpperCase();
    scholarFolders[cleanName] = getOrCreateFolder_(root, cleanName);
  });

  return { root, pending, skipped, scholarFolders };
}

function getOrCreateScholarFolder_(folders, folderName) {
  const cleanName = folderName.trim().toUpperCase();
  if (!folders.scholarFolders[cleanName]) {
    folders.scholarFolders[cleanName] = getOrCreateFolder_(folders.root, cleanName);
  }
  return folders.scholarFolders[cleanName];
}

function getPendingFiles_(pendingFolder) {
  const iter = pendingFolder.getFiles();
  const res = [];
  while (iter.hasNext()) {
    const file = iter.next();
    if (!(file.getDescription() || '').includes(CONFIG.SKIP_TAG)) {
      res.push(file);
    }
  }
  return res.sort((a, b) => a.getName().localeCompare(b.getName()));
}

function moveToSkippedFolder_(file, skippedFolder, reason) {
  try {
    file.setDescription(`${CONFIG.SKIP_TAG} ${reason}`);
  } catch (e) {
    console.error('Failed to tag skipped file:', e);
  }
  safeMove_(file, skippedFolder);
}

function safeMove_(file, folder) {
  try { file.moveTo(folder); } catch (e) { console.error('Move failed:', e); }
}

function ensureSheet_(ss, name, headers) {
  let sheet = ss.getSheetByName(name) || ss.insertSheet(name);
  const minCols = headers ? headers.length : HEADERS.length;
  if (sheet.getMaxColumns() < minCols) {
    sheet.insertColumnsAfter(sheet.getMaxColumns(), minCols - sheet.getMaxColumns());
  }

  SpreadsheetApp.flush();

  if (sheet.getLastRow() === 0 && headers) {
    sheet.getRange(1, 1, 1, headers.length)
      .setValues([headers])
      .setBackground('#1B5E20')
      .setFontColor('#FFFFFF')
      .setFontWeight('bold');
  }

  if (name === CONFIG.SHEET_NAME) {
    const maxRows = sheet.getMaxRows();
    if (maxRows > 1) {
      sheet.getRange(2, COLUMNS.DAILY_HOURS_NUM + 1, maxRows - 1, 1).setNumberFormat('0.00');
      sheet.getRange(2, COLUMNS.OVERALL_TOTAL_HOURS + 1, maxRows - 1, 1).setNumberFormat('0.00');
    }
  }

  SpreadsheetApp.flush();
  return sheet;
}

function setupSheetHeaders() {
  const sheet = ensureSheet_(SpreadsheetApp.getActiveSpreadsheet(), CONFIG.SHEET_NAME, HEADERS);
  if (sheet.getMaxRows() > 1) {
    sheet.getRange(2, COLUMNS.DAILY_HOURS_NUM + 1, sheet.getMaxRows() - 1, 1).setNumberFormat('0.00');
    sheet.getRange(2, COLUMNS.OVERALL_TOTAL_HOURS + 1, sheet.getMaxRows() - 1, 1).setNumberFormat('0.00');
  }
  SpreadsheetApp.getActive().toast('OSA DTR Sheet ready.', 'Setup', 5);
}

function logRun_(ss, tally, runtime) {
  const runHeaders = ['Timestamp', 'Processed', 'Needs Review', 'Duplicates', 'Errors', 'Runtime (s)', 'Skipped (Unlisted)'];
  const sheet = ensureSheet_(ss, CONFIG.RUN_LOG_SHEET_NAME, runHeaders);
  if (sheet.getLastRow() >= 1 && !sheet.getRange(1, 7).getValue()) {
    sheet.getRange(1, 7)
      .setValue('Skipped (Unlisted)')
      .setBackground('#1B5E20')
      .setFontColor('#FFFFFF')
      .setFontWeight('bold');
  }
  sheet.appendRow([new Date(), tally.processed, tally.review, tally.duplicate, tally.error, runtime, tally.skipped || 0]);
}

function logOCRError_(ss, file, err) {
  const sheet = ensureSheet_(ss, 'OCR Errors', ['Timestamp', 'File Name', 'Error']);
  sheet.appendRow([new Date(), file, String(err)]);
}

/* ============================================================================
 * SCHEDULE-BASED ABSENCE, COMPENSATION & DUTY HOURS AGGREGATION ENGINE
 * ========================================================================== */

function generateDutyHoursAndAttendanceReport() {
  const ss = SpreadsheetApp.getActiveSpreadsheet();
  const src = ss.getSheetByName(CONFIG.SHEET_NAME);
  if (!src || src.getLastRow() <= 1) {
    ss.toast('No DTR records found in OSA DTR sheet yet.', 'Report', 6);
    return;
  }

  const rows = src.getRange(2, 1, src.getLastRow() - 1, HEADERS.length).getValues();
  const agg = aggregateScheduleBasedAttendance_(rows);

  writeAbsenceCompensationSheet_(ss, agg);
  writeDutyHoursTotalsSheet_(ss, agg);
  writeAttendanceChartsSheet_(ss, agg);

  ss.toast(
    `Updated "${CONFIG.ABSENCE_COMP_SHEET_NAME}", "${CONFIG.TOTALS_SHEET_NAME}", and "${CONFIG.ATTENDANCE_CHARTS_SHEET_NAME}".`,
    'Reports Ready',
    6
  );
}

function buildDateInfoFromYMD_(year, month, day) {
  const d = new Date(year, month - 1, day);
  if (isNaN(d.getTime())) return null;

  const pad = n => String(n).padStart(2, '0');
  const y = d.getFullYear();
  const m = d.getMonth() + 1;
  const dd = d.getDate();

  const isoDate = `${y}-${pad(m)}-${pad(dd)}`;
  const monthKey = `${y}-${pad(m)}`;
  const halfKey = m <= 6 ? `${y} H1 (Jan-Jun)` : `${y} H2 (Jul-Dec)`;
  const yearKey = String(y);
  const dayName = DAY_NAMES[d.getDay()];

  const dow = d.getDay();
  const diffToMon = dow === 0 ? -6 : 1 - dow;
  const mon = new Date(y, m - 1, dd + diffToMon);
  const sun = new Date(mon.getFullYear(), mon.getMonth(), mon.getDate() + 6);
  const fmt = dt => `${dt.getFullYear()}-${pad(dt.getMonth() + 1)}-${pad(dt.getDate())}`;
  const weekKey = `${fmt(mon)} to ${fmt(sun)}`;

  return {
    dateObj: d,
    isoDate,
    dayName,
    weekKey,
    weekStart: { year: mon.getFullYear(), month: mon.getMonth() + 1, day: mon.getDate() },
    monthKey,
    halfKey,
    yearKey
  };
}

function parseSheetDate_(cellVal) {
  if (cellVal instanceof Date && !isNaN(cellVal.getTime())) {
    return buildDateInfoFromYMD_(cellVal.getFullYear(), cellVal.getMonth() + 1, cellVal.getDate());
  }

  const s = String(cellVal || '').trim();
  if (!s) return null;

  let m = s.match(/^(\d{1,2})[-/](\d{1,2})[-/](\d{4})$/);
  if (m) {
    return buildDateInfoFromYMD_(parseInt(m[3], 10), parseInt(m[1], 10), parseInt(m[2], 10));
  }

  m = s.match(/^(\d{4})[-/](\d{1,2})[-/](\d{1,2})$/);
  if (m) {
    return buildDateInfoFromYMD_(parseInt(m[1], 10), parseInt(m[2], 10), parseInt(m[3], 10));
  }

  return null;
}

/**
 * Reads duty hours strictly from "Daily Hours (Numeric)" (Column M) with exact minute precision.
 * Completely ignores "Daily Hours (Written)" (Column L).
 */
function getActualRowHours_(r) {
  const raw = r[COLUMNS.DAILY_HOURS_NUM];
  if (typeof raw === 'number' && !isNaN(raw)) {
    return roundHoursExact_(raw);
  }
  const parsed = parseFloat(String(raw || '').replace(/[^\d.-]/g, ''));
  return isNaN(parsed) ? 0 : roundHoursExact_(parsed);
}

function getCompensationStatus_(absentDays, owedHrs, compHrs) {
  const remaining = Math.max(0, Math.round((owedHrs - compHrs) * 100) / 100);
  if (owedHrs <= CONFIG.HOURS_MISMATCH_TOLERANCE && absentDays === 0) {
    return 'COMPLETE (No Absence)';
  }
  if (remaining <= CONFIG.HOURS_MISMATCH_TOLERANCE) {
    return 'COMPENSATED';
  }
  if (compHrs > 0) {
    return 'PARTIALLY COMPENSATED';
  }
  return absentDays > 0 ? 'UNCOMPENSATED' : 'UNDERTIME (Uncompensated)';
}

function aggregateScheduleBasedAttendance_(rows) {
  const now = new Date();
  const todayEnd = new Date(now.getFullYear(), now.getMonth(), now.getDate(), 23, 59, 59, 999);

  const scholarRecords = {};
  const allActiveWeeks = {};

  const ensureScholarRec = (surnameKey, area) => {
    if (!scholarRecords[surnameKey]) {
      scholarRecords[surnameKey] = {
        surname: surnameKey,
        displayName: surnameKey, // Last name only
        area: area || 'Checkers',
        campuses: SCHOLAR_SCHEDULES[surnameKey] ? SCHOLAR_SCHEDULES[surnameKey].campuses.join(', ') : 'Unlisted',
        weeks: {},
        loggedDays: {}
      };
    }
    return scholarRecords[surnameKey];
  };

  rows.forEach(r => {
    const rawName = String(r[COLUMNS.SCHOLAR_NAME] || '').trim().toUpperCase();
    if (!rawName || rawName === 'UNKNOWN') return;

    const surnameKey = matchKnownSurname_(rawName);
    if (CONFIG.ONLY_KNOWN_SURNAMES && !surnameKey) return;

    const canonicalName = surnameKey || rawName;
    const area = String(r[COLUMNS.AREA] || 'Checkers').trim();
    const dateInfo = parseSheetDate_(r[COLUMNS.DATE]);
    if (!dateInfo) return;

    const rec = ensureScholarRec(canonicalName, area);
    rec.weeks[dateInfo.weekKey] = dateInfo.weekStart;
    allActiveWeeks[dateInfo.weekKey] = dateInfo.weekStart;

    // Strictly from "Daily Hours (Numeric)" — ignores "Daily Hours (Written)"
    const hours = getActualRowHours_(r);
    const isMarkedAbsent = String(r[COLUMNS.TIME_IN_1] || '').toUpperCase().includes('ABSENT') || hours <= 0;

    if (!rec.loggedDays[dateInfo.isoDate]) {
      rec.loggedDays[dateInfo.isoDate] = {
        dateInfo,
        actualHrs: 0,
        markedAbsent: false
      };
    }
    rec.loggedDays[dateInfo.isoDate].actualHrs += hours;
    if (isMarkedAbsent && rec.loggedDays[dateInfo.isoDate].actualHrs <= 0) {
      rec.loggedDays[dateInfo.isoDate].markedAbsent = true;
    } else if (hours > 0) {
      rec.loggedDays[dateInfo.isoDate].markedAbsent = false;
    }
  });

  if (CONFIG.INCLUDE_UNSUBMITTED_WEEKS) {
    Object.keys(SCHOLAR_SCHEDULES).forEach(surnameKey => {
      const rec = ensureScholarRec(surnameKey, 'Checkers');
      Object.keys(allActiveWeeks).forEach(wkKey => {
        rec.weeks[wkKey] = allActiveWeeks[wkKey];
      });
    });
  }

  const dailyList = [];
  const absenceCompLog = [];
  const weekMap = {};
  const monthMap = {};
  const halfMap = {};
  const yearMap = {};
  const overallMap = {};

  const ensureBucket = (map, period, rec) => {
    const key = `${period}||${rec.surname}`;
    if (!map[key]) {
      map[key] = {
        period,
        surname: rec.surname,
        scholar: rec.displayName,
        area: rec.area,
        campuses: rec.campuses,
        scheduledDays: 0,
        presentDays: 0,
        absentDays: 0,
        scheduledHrs: 0,
        actualHrs: 0,
        owedHrs: 0,
        compHrs: 0
      };
    }
    return map[key];
  };

  Object.values(scholarRecords).forEach(rec => {
    const schedule = SCHOLAR_SCHEDULES[rec.surname];
    const evaluatedDates = new Set();

    // 1. Evaluate every scheduled day (Mon-Sat) in each active week for this scholar
    if (schedule) {
      Object.keys(rec.weeks).forEach(wkKey => {
        const ws = rec.weeks[wkKey];
        for (let offset = 0; offset < 6; offset++) {
          const dInfo = buildDateInfoFromYMD_(ws.year, ws.month, ws.day + offset);
          if (!dInfo) continue;

          const dayShifts = schedule.days[dInfo.dayName];
          if (!dayShifts || dayShifts.length === 0) continue;
          if (dInfo.dateObj.getTime() > todayEnd.getTime()) continue;

          evaluatedDates.add(dInfo.isoDate);

          const scheduledHrs = getScheduledDayHours_(dayShifts);
          const logged = rec.loggedDays[dInfo.isoDate];
          const actualHrs = logged ? roundHoursExact_(logged.actualHrs) : 0;
          const isAbsent = !logged || logged.markedAbsent || actualHrs <= 0;

          let attendanceLabel = 'Present';
          let owed = 0;
          let comp = 0;

          if (isAbsent) {
            attendanceLabel = 'ABSENT (Scheduled)';
            owed = scheduledHrs;
            absenceCompLog.push({
              date: dInfo.isoDate,
              day: dInfo.dayName,
              week: dInfo.weekKey,
              scholar: rec.displayName,
              type: 'ABSENT (Scheduled Day)',
              shifts: formatShiftSummary_(dayShifts),
              scheduledHrs,
              actualHrs: 0,
              deltaHrs: -scheduledHrs,
              note: `Missed scheduled duty (${scheduledHrs.toFixed(2)}h owed)`
            });
          } else {
            const diff = roundHoursExact_(actualHrs - scheduledHrs);
            if (diff < -CONFIG.HOURS_MISMATCH_TOLERANCE) {
              owed = Math.abs(diff);
              attendanceLabel = `Present (Undertime -${owed.toFixed(2)}h)`;
              absenceCompLog.push({
                date: dInfo.isoDate,
                day: dInfo.dayName,
                week: dInfo.weekKey,
                scholar: rec.displayName,
                type: 'UNDERTIME',
                shifts: formatShiftSummary_(dayShifts),
                scheduledHrs,
                actualHrs,
                deltaHrs: -owed,
                note: `Short by ${owed.toFixed(2)}h vs schedule`
              });
            } else if (diff > 0) {
              comp = diff;
              attendanceLabel = `Present (+${comp.toFixed(2)}h Extra)`;
              if (diff >= 0.25) {
                absenceCompLog.push({
                  date: dInfo.isoDate,
                  day: dInfo.dayName,
                  week: dInfo.weekKey,
                  scholar: rec.displayName,
                  type: 'EXTRA DUTY (Compensation)',
                  shifts: formatShiftSummary_(dayShifts),
                  scheduledHrs,
                  actualHrs,
                  deltaHrs: comp,
                  note: `+${comp.toFixed(2)}h credited toward absences/undertime`
                });
              }
            }
          }

          dailyList.push({
            date: dInfo.isoDate,
            day: dInfo.dayName,
            scholar: rec.displayName,
            area: rec.area,
            status: attendanceLabel,
            scheduledHrs,
            actualHrs
          });

          const buckets = [
            ensureBucket(weekMap, dInfo.weekKey, rec),
            ensureBucket(monthMap, dInfo.monthKey, rec),
            ensureBucket(halfMap, dInfo.halfKey, rec),
            ensureBucket(yearMap, dInfo.yearKey, rec),
            ensureBucket(overallMap, 'ALL TIME', rec)
          ];

          buckets.forEach(b => {
            b.scheduledDays += 1;
            b.scheduledHrs += scheduledHrs;
            b.actualHrs += actualHrs;
            if (isAbsent) b.absentDays += 1;
            else b.presentDays += 1;
            b.owedHrs += owed;
            b.compHrs += comp;
          });
        }
      });
    }

    // 2. Evaluate logged dates that were NOT scheduled days (Make-Up / Compensation Duty)
    Object.keys(rec.loggedDays).forEach(isoDate => {
      if (evaluatedDates.has(isoDate)) return;

      const logged = rec.loggedDays[isoDate];
      const dInfo = logged.dateInfo;
      const actualHrs = roundHoursExact_(logged.actualHrs);
      const isMakeUp = Boolean(schedule && actualHrs > 0);
      const isUnlistedAbsent = !schedule && (logged.markedAbsent || actualHrs <= 0);

      dailyList.push({
        date: dInfo.isoDate,
        day: dInfo.dayName,
        scholar: rec.displayName,
        area: rec.area,
        status: isMakeUp
          ? `MAKE-UP DUTY (+${actualHrs.toFixed(2)}h)`
          : (isUnlistedAbsent ? 'ABSENT' : 'Present (Unscheduled)'),
        scheduledHrs: 0,
        actualHrs
      });

      if (isMakeUp) {
        absenceCompLog.push({
          date: dInfo.isoDate,
          day: dInfo.dayName,
          week: dInfo.weekKey,
          scholar: rec.displayName,
          type: 'MAKE-UP DUTY (Compensation)',
          shifts: 'Unscheduled Off-Day Duty',
          scheduledHrs: 0,
          actualHrs,
          deltaHrs: actualHrs,
          note: `+${actualHrs.toFixed(2)}h compensation duty rendered`
        });
      }

      const buckets = [
        ensureBucket(weekMap, dInfo.weekKey, rec),
        ensureBucket(monthMap, dInfo.monthKey, rec),
        ensureBucket(halfMap, dInfo.halfKey, rec),
        ensureBucket(yearMap, dInfo.yearKey, rec),
        ensureBucket(overallMap, 'ALL TIME', rec)
      ];

      buckets.forEach(b => {
        b.actualHrs += actualHrs;
        if (isUnlistedAbsent) {
          b.absentDays += 1;
        } else if (actualHrs > 0) {
          b.presentDays += 1;
          if (isMakeUp) b.compHrs += actualHrs;
        }
      });
    });
  });

  const finalizeBuckets = map =>
    Object.values(map)
      .map(b => {
        const scheduledHrs = Math.round(b.scheduledHrs * 100) / 100;
        const actualHrs = Math.round(b.actualHrs * 100) / 100;
        const owedHrs = Math.round(b.owedHrs * 100) / 100;
        const compHrs = Math.round(b.compHrs * 100) / 100;
        const remainingOwed = Math.max(0, Math.round((owedHrs - compHrs) * 100) / 100);
        const compStatus = getCompensationStatus_(b.absentDays, owedHrs, compHrs);

        return {
          period: b.period,
          scholar: b.scholar,
          area: b.area,
          campuses: b.campuses,
          scheduledDays: b.scheduledDays,
          presentDays: b.presentDays,
          absentDays: b.absentDays,
          scheduledHrs,
          actualHrs,
          owedHrs,
          compHrs,
          remainingOwed,
          compStatus
        };
      })
      .sort((a, b) => a.period.localeCompare(b.period) || a.scholar.localeCompare(b.scholar));

  dailyList.sort((a, b) => a.date.localeCompare(b.date) || a.scholar.localeCompare(b.scholar));
  absenceCompLog.sort((a, b) => a.date.localeCompare(b.date) || a.scholar.localeCompare(b.scholar));

  return {
    overall: finalizeBuckets(overallMap),
    daily: dailyList,
    weekly: finalizeBuckets(weekMap),
    monthly: finalizeBuckets(monthMap),
    halfYearly: finalizeBuckets(halfMap),
    yearly: finalizeBuckets(yearMap),
    absenceCompLog
  };
}

function writeAbsenceCompensationSheet_(ss, agg) {
  const sheet = ensureSheet_(ss, CONFIG.ABSENCE_COMP_SHEET_NAME, null);
  sheet.clear();
  sheet.getCharts().forEach(c => sheet.removeChart(c));

  sheet.getRange(1, 1, 1, 11).merge()
    .setValue('📋 OSA ABSENCE & COMPENSATION TRACKER (BASED ON 2ND SEM CHECKERS SCHEDULE)')
    .setFontWeight('bold')
    .setFontSize(12)
    .setBackground('#E8F5E9')
    .setFontColor('#1B5E20');

  let currentRow = 3;

  sheet.getRange(currentRow, 1, 1, 11).merge()
    .setValue('SCHOLAR COMPENSATION SUMMARY (CUMULATIVE)')
    .setFontWeight('bold')
    .setBackground('#C8E6C9')
    .setFontColor('#1B5E20');
  currentRow++;

  const summaryHeaders = [
    'Scholar Name', 'Campuses', 'Scheduled Days', 'Present Days', 'Absent Days',
    'Scheduled Hrs', 'Actual Duty Hrs', 'Missed / Owed Hrs', 'Compensation Hrs',
    'Remaining Owed Hrs', 'Compensation Status'
  ];
  sheet.getRange(currentRow, 1, 1, 11)
    .setValues([summaryHeaders])
    .setBackground('#1B5E20')
    .setFontColor('#FFFFFF')
    .setFontWeight('bold');
  currentRow++;

  if (agg.overall.length > 0) {
    const summaryData = agg.overall.map(x => [
      x.scholar, x.campuses, x.scheduledDays, x.presentDays, x.absentDays,
      x.scheduledHrs, x.actualHrs, x.owedHrs, x.compHrs, x.remainingOwed, x.compStatus
    ]);
    sheet.getRange(currentRow, 1, summaryData.length, 11).setValues(summaryData);
    sheet.getRange(currentRow, 6, summaryData.length, 5).setNumberFormat('0.00');

    const statusColors = summaryData.map(row => {
      const st = row[10];
      if (st === 'COMPENSATED' || st === 'COMPLETE (No Absence)') return ['#E8F5E9'];
      if (st === 'PARTIALLY COMPENSATED') return ['#FFF8E1'];
      return ['#FFEBEE'];
    });
    sheet.getRange(currentRow, 11, summaryData.length, 1).setBackgrounds(statusColors);
    currentRow += summaryData.length;
  } else {
    sheet.getRange(currentRow, 1).setValue('No records');
    currentRow++;
  }

  currentRow += 2;

  sheet.getRange(currentRow, 1, 1, 10).merge()
    .setValue('DETAILED ABSENCE, UNDERTIME & MAKE-UP DUTY LOG')
    .setFontWeight('bold')
    .setBackground('#C8E6C9')
    .setFontColor('#1B5E20');
  currentRow++;

  const logHeaders = [
    'Date', 'Day', 'Week (Mon-Sun)', 'Scholar Name', 'Record Type',
    'Scheduled Shift(s)', 'Scheduled Hrs', 'Actual Hrs', 'Hours (-Owed / +Credit)', 'Notes'
  ];
  sheet.getRange(currentRow, 1, 1, 10)
    .setValues([logHeaders])
    .setBackground('#1B5E20')
    .setFontColor('#FFFFFF')
    .setFontWeight('bold');
  currentRow++;

  if (agg.absenceCompLog.length > 0) {
    const logData = agg.absenceCompLog.map(item => [
      item.date, item.day, item.week, item.scholar, item.type,
      item.shifts, item.scheduledHrs, item.actualHrs, item.deltaHrs, item.note
    ]);
    sheet.getRange(currentRow, 1, logData.length, 10).setValues(logData);
    sheet.getRange(currentRow, 7, logData.length, 3).setNumberFormat('0.00');

    const typeColors = logData.map(row => {
      if (row[4].startsWith('ABSENT')) return ['#FFEBEE'];
      if (row[4].startsWith('UNDERTIME')) return ['#FFF8E1'];
      return ['#E8F5E9'];
    });
    sheet.getRange(currentRow, 5, logData.length, 1).setBackgrounds(typeColors);
  } else {
    sheet.getRange(currentRow, 1).setValue('No absences, undertime, or make-up duty logged yet.');
  }

  for (let c = 1; c <= 11; c++) {
    sheet.autoResizeColumn(c);
  }
}

function writeDutyHoursTotalsSheet_(ss, agg) {
  const sheet = ensureSheet_(ss, CONFIG.TOTALS_SHEET_NAME, null);
  sheet.clear();
  sheet.getCharts().forEach(c => sheet.removeChart(c));

  sheet.getRange(1, 1, 1, 10).merge()
    .setValue('📋 OSA DUTY HOURS TOTALS (EXACT MINUTES FROM DAILY HOURS NUMERIC) & SCHEDULE COMPLIANCE')
    .setFontWeight('bold')
    .setFontSize(12)
    .setBackground('#E8F5E9')
    .setFontColor('#1B5E20');

  let currentRow = 3;

  const writePeriodSection = (title, periodHeader, list) => {
    sheet.getRange(currentRow, 1, 1, 10).merge()
      .setValue(title)
      .setFontWeight('bold')
      .setBackground('#C8E6C9')
      .setFontColor('#1B5E20');
    currentRow++;

    const headers = [
      periodHeader, 'Scholar Name', 'Area', 'Present Days', 'Absent Days',
      'Scheduled Hrs', 'Actual Duty Hrs', 'Compensated Hrs', 'Remaining Owed Hrs', 'Compensation Status'
    ];
    sheet.getRange(currentRow, 1, 1, 10)
      .setValues([headers])
      .setBackground('#1B5E20')
      .setFontColor('#FFFFFF')
      .setFontWeight('bold');
    currentRow++;

    if (list.length > 0) {
      const values = list.map(x => [
        x.period, x.scholar, x.area, x.presentDays, x.absentDays,
        x.scheduledHrs, x.actualHrs, x.compHrs, x.remainingOwed, x.compStatus
      ]);
      sheet.getRange(currentRow, 1, values.length, 10).setValues(values);
      sheet.getRange(currentRow, 6, values.length, 4).setNumberFormat('0.00');
      currentRow += values.length;
    } else {
      sheet.getRange(currentRow, 1).setValue('No records');
      currentRow++;
    }

    currentRow += 2;
  };

  writePeriodSection('YEARLY DUTY HOURS (FROM DAILY HOURS NUMERIC)', 'Year', agg.yearly);
  writePeriodSection('6-MONTH (SEMI-ANNUAL) DUTY HOURS (FROM DAILY HOURS NUMERIC)', '6-Month Period', agg.halfYearly);
  writePeriodSection('MONTHLY DUTY HOURS (FROM DAILY HOURS NUMERIC)', 'Month', agg.monthly);
  writePeriodSection('WEEKLY DUTY HOURS (FROM DAILY HOURS NUMERIC)', 'Week (Mon-Sun)', agg.weekly);

  sheet.getRange(currentRow, 1, 1, 7).merge()
    .setValue('DAILY DUTY HOURS (INCLUDING SCHEDULED ABSENCES & MAKE-UP DAYS)')
    .setFontWeight('bold')
    .setBackground('#C8E6C9')
    .setFontColor('#1B5E20');
  currentRow++;

  sheet.getRange(currentRow, 1, 1, 7)
    .setValues([['Date', 'Day', 'Scholar Name', 'Area', 'Attendance / Duty Status', 'Scheduled Hrs', 'Actual Duty Hrs']])
    .setBackground('#1B5E20')
    .setFontColor('#FFFFFF')
    .setFontWeight('bold');
  currentRow++;

  if (agg.daily.length > 0) {
    const dailyValues = agg.daily.map(d => [
      d.date, d.day, d.scholar, d.area, d.status, d.scheduledHrs, d.actualHrs
    ]);
    sheet.getRange(currentRow, 1, dailyValues.length, 7).setValues(dailyValues);
    sheet.getRange(currentRow, 6, dailyValues.length, 2).setNumberFormat('0.00');
  } else {
    sheet.getRange(currentRow, 1).setValue('No records');
  }

  for (let c = 1; c <= 10; c++) {
    sheet.autoResizeColumn(c);
  }
}

function writeAttendanceChartsSheet_(ss, agg) {
  const sheet = ensureSheet_(ss, CONFIG.ATTENDANCE_CHARTS_SHEET_NAME, null);
  sheet.clear();
  sheet.getCharts().forEach(c => sheet.removeChart(c));

  sheet.getRange(1, 1, 1, 6).merge()
    .setValue('📊 OSA ATTENDANCE DASHBOARD: PRESENT VS. ABSENT DAYS (WEEKLY / MONTHLY / YEARLY)')
    .setFontWeight('bold')
    .setFontSize(12)
    .setBackground('#E8F5E9')
    .setFontColor('#1B5E20');

  let currentRow = 3;
  let nextChartRow = 3;
  const CHART_VERTICAL_ROWS = 20;

  const writeAttendanceBlock = (sectionTitle, chartTitle, list) => {
    const sectionStartRow = Math.max(currentRow, nextChartRow);
    currentRow = sectionStartRow;

    sheet.getRange(currentRow, 1, 1, 6).merge()
      .setValue(sectionTitle)
      .setFontWeight('bold')
      .setBackground('#C8E6C9')
      .setFontColor('#1B5E20');
    currentRow++;

    const headerRow = currentRow;
    sheet.getRange(headerRow, 1, 1, 6)
      .setValues([['Scholar & Period', 'Present Days', 'Absent Days', 'Actual Duty Hrs', 'Remaining Owed Hrs', 'Status']])
      .setBackground('#1B5E20')
      .setFontColor('#FFFFFF')
      .setFontWeight('bold');
    currentRow++;

    if (list.length > 0) {
      const tableData = list.map(x => [
        `${x.scholar} (${x.period})`,
        x.presentDays,
        x.absentDays,
        x.actualHrs,
        x.remainingOwed,
        x.compStatus
      ]);

      sheet.getRange(currentRow, 1, tableData.length, 6).setValues(tableData);
      sheet.getRange(currentRow, 4, tableData.length, 2).setNumberFormat('0.00');

      const chart = sheet.newChart()
        .setChartType(Charts.ChartType.COLUMN)
        .addRange(sheet.getRange(headerRow, 1, tableData.length + 1, 3))
        .setPosition(sectionStartRow, 8, 0, 0)
        .setOption('title', chartTitle)
        .setOption('isStacked', false)
        .setOption('legend', { position: 'top' })
        .setOption('hAxis', { title: 'Scholar & Period', slantedText: true, slantedTextAngle: 35 })
        .setOption('vAxis', { title: 'Number of Days', minValue: 0 })
        .setOption('colors', ['#2E7D32', '#C62828'])
        .setOption('width', 680)
        .setOption('height', 360)
        .build();
      sheet.insertChart(chart);

      currentRow += tableData.length + 2;
      nextChartRow = sectionStartRow + CHART_VERTICAL_ROWS;
    } else {
      sheet.getRange(currentRow, 1).setValue('No records available');
      currentRow += 3;
      nextChartRow = currentRow;
    }
  };

  writeAttendanceBlock(
    'WEEKLY ATTENDANCE (PRESENT VS. ABSENT)',
    'Weekly Present vs. Absent Days (Schedule-Based)',
    agg.weekly
  );

  writeAttendanceBlock(
    'MONTHLY ATTENDANCE (PRESENT VS. ABSENT)',
    'Monthly Present vs. Absent Days (Schedule-Based)',
    agg.monthly
  );

  writeAttendanceBlock(
    'YEARLY ATTENDANCE (PRESENT VS. ABSENT)',
    'Yearly Present vs. Absent Days (Schedule-Based)',
    agg.yearly
  );

  for (let c = 1; c <= 6; c++) {
    sheet.autoResizeColumn(c);
  }
}

/* ============================================================================
 * EXISTING MONTHLY & ALL-TIME SUMMARY REPORTS
 * ========================================================================== */

function generateDTRSummaryOSANow() {
  const ss = SpreadsheetApp.getActiveSpreadsheet();

  generateSummaryWithCharts_(ss, 'All Time', null);

  const src = ss.getSheetByName(CONFIG.SHEET_NAME);
  if (!src || src.getLastRow() <= 1) return;

  const rows = src.getRange(2, 1, src.getLastRow() - 1, HEADERS.length).getValues();
  const months = new Set();

  rows.forEach(r => {
    const ym = extractYearMonth_(r[COLUMNS.DATE]);
    if (ym) months.add(ym);
  });

  months.forEach(month => generateSummaryWithCharts_(ss, month, month));

  const agg = aggregateScheduleBasedAttendance_(rows);
  writeAbsenceCompensationSheet_(ss, agg);
  writeDutyHoursTotalsSheet_(ss, agg);
  writeAttendanceChartsSheet_(ss, agg);

  ss.toast('All summaries, absence/compensation logs, duty totals, and attendance charts updated.', 'Summary Complete', 6);
}

function extractYearMonth_(cellVal) {
  if (cellVal instanceof Date) {
    return `${cellVal.getFullYear()}-${String(cellVal.getMonth() + 1).padStart(2, '0')}`;
  }
  const dateStr = String(cellVal || '').trim();
  const m = dateStr.match(/^(\d{2})[-/](\d{2})[-/](\d{4})/);
  return m ? `${m[3]}-${m[1]}` : null;
}

function generateSummaryWithCharts_(ss, label, monthFilter) {
  const src = ss.getSheetByName(CONFIG.SHEET_NAME);
  if (!src || src.getLastRow() <= 1) return;

  const rows = src.getRange(2, 1, src.getLastRow() - 1, HEADERS.length).getValues();

  const scholarMap = {};
  const areaMap = {};

  rows.forEach(r => {
    const rowMonth = extractYearMonth_(r[COLUMNS.DATE]) || 'Unknown';
    if (monthFilter && rowMonth !== monthFilter) return;

    const rawScholar = String(r[COLUMNS.SCHOLAR_NAME] || 'UNKNOWN').trim();
    const matched = matchKnownSurname_(rawScholar);
    if (CONFIG.ONLY_KNOWN_SURNAMES && !matched) return;

    const scholar = matched || rawScholar;
    const area = String(r[COLUMNS.AREA] || 'UNKNOWN').trim();
    const hours = getActualRowHours_(r); // Strictly from Daily Hours (Numeric)
    const signed = String(r[COLUMNS.SUPERVISOR_SIGNED] || '').trim().toUpperCase() === 'YES';

    if (!scholarMap[scholar]) {
      scholarMap[scholar] = { area, days: 0, totalHours: 0, signedDays: 0, unsignedDays: 0 };
    }
    scholarMap[scholar].days++;
    scholarMap[scholar].totalHours += hours;
    if (signed) scholarMap[scholar].signedDays++;
    else scholarMap[scholar].unsignedDays++;

    if (!areaMap[area]) {
      areaMap[area] = { scholars: new Set(), days: 0, totalHours: 0 };
    }
    areaMap[area].scholars.add(scholar);
    areaMap[area].days++;
    areaMap[area].totalHours += hours;
  });

  const sortedScholars = Object.keys(scholarMap).sort((a, b) => a.localeCompare(b));
  if (sortedScholars.length === 0) return;

  const sheetName = `OSA DTR Summary - ${label}`;
  const sumSheet = ensureSheet_(ss, sheetName, null);

  sumSheet.clear();
  sumSheet.getCharts().forEach(c => sumSheet.removeChart(c));

  sumSheet.getRange(1, 1, 1, 6).merge()
    .setValue(`📋 OSA / LUNAS DUTY HOURS SUMMARY (${label.toUpperCase()})`)
    .setFontWeight('bold')
    .setFontSize(12)
    .setBackground('#E8F5E9')
    .setFontColor('#1B5E20');

  const scholarHeaders = ['Scholar Name', 'Area of Assignment', 'Days Logged', 'Total Hours', 'Signed Days', 'Unsigned Days'];
  sumSheet.getRange(2, 1, 1, 6)
    .setValues([scholarHeaders])
    .setBackground('#1B5E20')
    .setFontColor('#FFFFFF')
    .setFontWeight('bold');

  const scholarData = sortedScholars.map(name => {
    const s = scholarMap[name];
    return [
      name,
      s.area,
      s.days,
      Math.round(s.totalHours * 100) / 100,
      s.signedDays,
      s.unsignedDays
    ];
  });

  sumSheet.getRange(3, 1, scholarData.length, 6).setValues(scholarData);
  sumSheet.getRange(3, 4, scholarData.length, 1).setNumberFormat('0.00');

  const scholarChart = sumSheet.newChart()
    .setChartType(Charts.ChartType.COLUMN)
    .addRange(sumSheet.getRange(2, 1, scholarData.length + 1, 1))
    .addRange(sumSheet.getRange(2, 4, scholarData.length + 1, 1))
    .setPosition(2, 8, 0, 0)
    .setOption('title', `OSA DTR (${label}): Total Duty Hours by Scholar`)
    .setOption('hAxis', { title: 'Scholar Name' })
    .setOption('vAxis', { title: 'Total Hours' })
    .setOption('colors', ['#1B5E20'])
    .build();
  sumSheet.insertChart(scholarChart);

  const areaStartRow = 3 + scholarData.length + 3;
  const sortedAreas = Object.keys(areaMap).sort((a, b) => a.localeCompare(b));
  const areaHeaders = ['Area of Assignment', 'Active Scholars', 'Days Logged', 'Total Hours'];

  sumSheet.getRange(areaStartRow, 1, 1, 4)
    .setValues([areaHeaders])
    .setBackground('#1B5E20')
    .setFontColor('#FFFFFF')
    .setFontWeight('bold');

  const areaData = sortedAreas.map(area => {
    const a = areaMap[area];
    return [
      area,
      a.scholars.size,
      a.days,
      Math.round(a.totalHours * 100) / 100
    ];
  });

  sumSheet.getRange(areaStartRow + 1, 1, areaData.length, 4).setValues(areaData);
  sumSheet.getRange(areaStartRow + 1, 4, areaData.length, 1).setNumberFormat('0.00');

  const areaChart = sumSheet.newChart()
    .setChartType(Charts.ChartType.COLUMN)
    .addRange(sumSheet.getRange(areaStartRow, 1, areaData.length + 1, 1))
    .addRange(sumSheet.getRange(areaStartRow, 4, areaData.length + 1, 1))
    .setPosition(areaStartRow, 8, 0, 0)
    .setOption('title', `OSA DTR (${label}): Total Duty Hours by Area`)
    .setOption('hAxis', { title: 'Area of Assignment' })
    .setOption('vAxis', { title: 'Total Hours' })
    .setOption('colors', ['#2E7D32'])
    .build();
  sumSheet.insertChart(areaChart);

  for (let c = 1; c <= 6; c++) {
    sumSheet.autoResizeColumn(c);
  }
}
