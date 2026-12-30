const double TITLEBAR_HEIGHT = 48.0;

// 窗口背景效果模式
const String WINDOW_EFFECT_TRANSPARENT = 'transparent';
const String WINDOW_EFFECT_ACRYLIC = 'acrylic';
const String WINDOW_EFFECT_OPAQUE = 'opaque';

// 主题明暗模式
const String kThemeModeDark = 'dark';
const String kThemeModeLight = 'light';
const String kThemeModeSystem = 'system';
const String kDefaultThemeMode = kThemeModeDark;

/// 默认主题色 (config `themeSeedColor` 缺省值, #RRGGBB)。
///
/// 与兄弟项目 Again 一致, 采用苹果绯红作为默认强调色。
const String kDefaultThemeSeedHex = '#FA2D48';

// 布尔开关缺省值 (读取处与重置块统一引用, 避免语义默认与重置默认不一致)。
// 默认值照搬 Again 项目。
const bool kDefaultRememberWindowPos = false;
const bool kDefaultRememberWindowSize = true;
