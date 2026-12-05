const applicationName = 'Classroom Monitor';
const universityShortName = 'LDCU';
const universityName = 'Liceo de Cagayan University';
const tagline = 'Committed to Total Human Formation';
const motto = 'Nil Sine Numine';
const mottoTranslation = 'Nothing without Divine Will';
const address =
    'Rodolfo N. Pelaez Blvd., Kauswagan, Cagayan de Oro City, 9000, Misamis Oriental, Philippines';
const logoPath = 'assets/images/liceo-logo.png';

const coreValues = <String>[
  'Excellence',
  'Integrity',
  'Loyalty',
  'Discipline',
  'Service',
];

const vision = '';
const mission = '';
const goal = '';
const objective = '';

const officialPhone = '';
const officialEmail = '';
const officialWebsite = '';

class UniversityStatement {
  const UniversityStatement(this.title, this.value);

  final String title;
  final String value;
}

const universityStatements = <UniversityStatement>[
  UniversityStatement('Vision', vision),
  UniversityStatement('Mission', mission),
  UniversityStatement('Goal', goal),
  UniversityStatement('Objective', objective),
];
