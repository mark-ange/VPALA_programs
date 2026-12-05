export const theme = {
  colors: {
    ink: "#321b22",
    muted: "#806d71",
    paper: "#faf7f5",
    surface: "#ffffff",
    line: "#eadfe0",
    brand: "#781f32",
    brandDark: "#571526",
    brandDeep: "#3d101d",
    brandSoft: "#f6e9ec",
    gold: "#d6a51d",
    goldDark: "#785200",
    goldSoft: "#fff2ce",
    white: "#ffffff",
    inverse: "#fbf5f1",
    inverseMuted: "#dbc8c8",
    inverseSoft: "#c5aeb0",
    inverseFaint: "#a98e91",
    inverseGold: "#fff3c7",
    transparentWhite7: "rgba(255,255,255,.07)",
    transparentWhite12: "rgba(255,255,255,.12)",
    transparentWhite5: "rgba(255,255,255,.045)",
    transparentWhite50: "rgba(255,255,255,.5)",
    transparentWhite82: "rgba(255,255,255,.82)",
    transparentWhite96: "rgba(255,255,255,.96)",
    focus: "rgba(120,31,50,.28)",
    cardBorder: "rgba(61,16,29,.07)",
    cardShadow: "rgba(61,16,29,.09)",
    focusShadow: "rgba(120,31,50,.09)",
    brandShadow: "rgba(87,21,38,.18)",
    toastShadow: "rgba(61,16,29,.16)",
    navActive: "rgba(214,165,29,.16)",
    inkDeep: "#321b22",
    softText: "#75666a",
    quietText: "#94868a",
    paleText: "#b1a6a8",
    maroonText: "#6b2334",
    goldText: "#76520a",
    goldPale: "#fff7e2",
    input: "#fffdfb",
    inputBorder: "#e5d9d9",
    inputPlaceholder: "#b6aaab",
    focusBorder: "#b97985",
    divider: "#f0e9e8",
    progressTrack: "#eee7e5",
    progressFill: "#b6872b",
    questionNumber: "#72535a",
    questionNumberBg: "#f4e9e9",
    controlBg: "#f5efed",
    controlText: "#807477",
    yesText: "#3f6a4b",
    yesBg: "#e7f0e4",
    yesShadow: "rgba(49,87,54,.09)",
    noText: "#9b563a",
    noBg: "#fff0df",
    noShadow: "rgba(97,55,24,.08)",
    buttonMuted: "#6e5e62",
    secondaryText: "#5c454b",
    secondaryBorder: "#e5d8d9",
    secondaryHoverBorder: "#c6aaad",
    secondaryHoverBg: "#fcf8f7",
    installBorder: "#e3d6d8",
    installHoverBorder: "#c6a9ad",
    installHoverBg: "#faf4f3",
    successText: "#5b4631",
    successBg: "#fff8eb",
    successBorder: "#eadcc3",
    statBorder: "#ece2e1",
    reportBorder: "#ece2e2",
    reportIconText: "#76283b",
    reportIconBg: "#f4e7e9",
    reportMuted: "#88797b",
    scoreText: "#684951",
    emptyBorder: "#e4d8d8",
    emptyText: "#817275",
    emptyStrong: "#4b373d",
    detailYes: "#47764e",
    detailNo: "#a26235",
    noticeText: "#604a35",
    noticeBg: "#f7efe3",
    mobileBorder: "#e9dddd",
    mobileMuted: "#8e7d81",
    loginGradientStart: "#571526",
    loginGradientEnd: "#32101d",
    goldRule: "#d6a51d",
    maroonRule: "#781f32"
  },
  shadow: "0 15px 44px rgba(61,16,29,.09)",
  cardShadow: "0 15px 44px rgba(61,16,29,.075)",
  primaryShadow: "0 5px 13px rgba(87,21,38,.18)",
  appleStatusBarStyle: "black-translucent"
};

function toKebabCase(value) {
  return value
    .replace(/[A-Z]/g, letter => `-${letter.toLowerCase()}`)
    .replace(/([a-z])(\d)/g, "$1-$2");
}

export function applyTheme() {
  const root = document.documentElement;
  for (const [name, value] of Object.entries(theme.colors)) {
    root.style.setProperty(`--color-${toKebabCase(name)}`, value);
  }
  root.style.setProperty(
    "--color-login-background",
    `radial-gradient(circle at 50% 30%, ${theme.colors.brand} 0%, transparent 58%), linear-gradient(145deg, ${theme.colors.brandDark}, ${theme.colors.loginGradientEnd})`
  );
  root.style.setProperty("--shadow", theme.cardShadow);
  root.style.setProperty("--primary-shadow", theme.primaryShadow);
  document.querySelector('meta[name="theme-color"]').content = theme.colors.brandDark;
  document.querySelector('meta[name="apple-mobile-web-app-status-bar-style"]').content = theme.appleStatusBarStyle;
}
