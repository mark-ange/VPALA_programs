import { liceoInfo, universityShortName } from "../constants/liceoInfo.js";

const sizes = new Set(["small", "medium", "large"]);

export function LiceoLogo(size = "small") {
  const safeSize = sizes.has(size) ? size : "small";
  return `<span class="liceo-logo liceo-logo--${safeSize}">
    <img src="${liceoInfo.logoPath}" alt="${liceoInfo.universityName} logo" onload="if(this.naturalWidth>1)this.parentElement.classList.add('has-logo')" onerror="this.hidden=true">
    <span class="liceo-logo__fallback" aria-hidden="true">${universityShortName}</span>
  </span>`;
}
