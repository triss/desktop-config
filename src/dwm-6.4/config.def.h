/* See LICENSE file for copyright and license details. */

#include <X11/XF86keysym.h>

/* appearance */
static const unsigned int borderpx  = 6;        /* border pixel of windows */
static const unsigned int snap      = 32;       /* snap pixel */
static const int showbar            = 1;        /* 0 means no bar */
static const int topbar             = 1;        /* 0 means bottom bar */
static const char *fonts[]          = { "FiraCode Nerd Font Mono:size=17" };
static const char dmenufont[]       = "FiraCode Nerd Font Mono:size=18.7";
static const char col_crust[]       = "#11111b";
static const char col_mantle[]      = "#181825";
static const char col_base[]        = "#1e1e2e";
static const char col_surface0[]    = "#313244";
static const char col_text[]        = "#cdd6f4";
static const char col_lavender[]    = "#b4befe";
static const char col_mauve[]       = "#cba6f7";
static const char col_green[]       = "#a6e3a1";
static const char col_peach[]       = "#fab387";
static const char *colors[][3]      = {
	/*               fg         bg         border   */
	[SchemeNorm]   = { col_text,     col_base,   col_surface0 },
	[SchemeSel]    = { col_crust,    col_mauve,  col_peach    },
	[SchemeStatus] = { col_green,    col_mantle, col_lavender },
};
static const unsigned int cornerradius = 12;

/* tagging */
static const char *tags[] = { "1", "2", "3", "4", "5", "6", "7", "8", "9" };

static const Rule rules[] = {
	/* xprop(1):
	 *	WM_CLASS(STRING) = instance, class
	 *	WM_NAME(STRING) = title
	 */
	/* class          instance    title       tags mask     isfloating   neverfocus   monitor */
	{ "Gimp",         NULL,       NULL,       0,            1,           0,           -1 },
	{ "Firefox",      NULL,       NULL,       1 << 8,       0,           0,           -1 },
	{ "stalonetray",  NULL,       NULL,       0,            1,           1,           -1 },
	{ "Stalonetray",  NULL,       NULL,       0,            1,           1,           -1 },
};

/* layout(s) */
static const float mfact     = 0.55; /* factor of master area size [0.05..0.95] */
static const int nmaster     = 1;    /* number of clients in master area */
static const int resizehints = 1;    /* 1 means respect size hints in tiled resizals */
static const int lockfullscreen = 1; /* 1 will force focus on the fullscreen window */
static const int smartgaps   = 1;    /* 1 means no outer gap when there is only one tiled window */
static const int startgaps   = 1;    /* 1 means gaps are enabled by default */
static const int gappih      = 10;   /* horizontal inner gap between windows */
static const int gappiv      = 10;   /* vertical inner gap between windows */
static const int gappoh      = 10;   /* horizontal outer gap between windows and screen edge */
static const int gappov      = 10;   /* vertical outer gap between windows and screen edge */

static const Layout layouts[] = {
	/* symbol     arrange function */
	{ "[D]",      deck },    /* first entry is default */
	{ "[]=",      tile },
	{ "[M]",      monocle },
	{ "><>",      NULL },    /* no layout function means floating behavior */
};

/* key definitions */
#define MODKEY Mod4Mask
#define TAGKEYS(KEY,TAG) \
	{ MODKEY,                       KEY,      view,           {.ui = 1 << TAG} }, \
	{ MODKEY|ControlMask,           KEY,      toggleview,     {.ui = 1 << TAG} }, \
	{ MODKEY|ShiftMask,             KEY,      tag,            {.ui = 1 << TAG} }, \
	{ MODKEY|ControlMask|ShiftMask, KEY,      toggletag,      {.ui = 1 << TAG} },

/* helper for spawning shell commands in the pre dwm-5.0 fashion */
#define SHCMD(cmd) { .v = (const char*[]){ "/bin/sh", "-c", cmd, NULL } }

/* commands */
static const char *dmenucmd[] = { "dmenu_run", "-fn", dmenufont, "-nb", col_crust, "-nf", col_text, "-sb", col_mauve, "-sf", col_crust, NULL };
static const char *termcmd[]  = { "st", NULL };
static const char *roficmd[]       = { "rofi", "-show", "combi", NULL };

static const Key keys[] = {
	/* modifier                     key        function        argument */
	{ 0,                            XF86XK_AudioMute,         spawn,          SHCMD("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle") },
	{ 0,                            XF86XK_AudioLowerVolume,  spawn,          SHCMD("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-") },
	{ 0,                            XF86XK_AudioRaiseVolume,  spawn,          SHCMD("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+") },
	{ 0,                            XF86XK_MonBrightnessDown, spawn,          SHCMD("brightnessctl -q -c backlight set 5%-") },
	{ 0,                            XF86XK_MonBrightnessUp,   spawn,          SHCMD("brightnessctl -q -c backlight set +5%") },
	{ 0,                            XF86XK_KbdBrightnessDown, spawn,          SHCMD("brightnessctl -q -c leds -d '*kbd_backlight' set 10%-") },
	{ 0,                            XF86XK_KbdBrightnessUp,   spawn,          SHCMD("brightnessctl -q -c leds -d '*kbd_backlight' set +10%") },
	{ MODKEY,                       XK_space,  spawn,          {.v = roficmd } },
	{ MODKEY,                       XK_w,      spawn,          SHCMD("$HOME/.local/bin/rofi-wifi") },
	{ MODKEY,                       XK_j,      focusstack,     {.i = +1 } },
	{ MODKEY,                       XK_k,      focusstack,     {.i = -1 } },
	{ MODKEY,                       XK_h,      setmfact,       {.f = -0.05} },
	{ MODKEY,                       XK_l,      setmfact,       {.f = +0.05} },
	{ MODKEY,                       XK_minus,  incgaps,        {.i = -1 } },
	{ MODKEY,                       XK_equal,  incgaps,        {.i = +1 } },
	{ MODKEY|ShiftMask,             XK_minus,  incigaps,       {.i = -1 } },
	{ MODKEY|ShiftMask,             XK_equal,  incigaps,       {.i = +1 } },
	{ MODKEY|ControlMask,           XK_minus,  incogaps,       {.i = -1 } },
	{ MODKEY|ControlMask,           XK_equal,  incogaps,       {.i = +1 } },
	{ MODKEY,                       XK_0,      togglegaps,     {0} },
	{ MODKEY|ShiftMask,             XK_0,      defaultgaps,    {0} },
	{ MODKEY,                       XK_Return, zoom,           {0} },
	{ MODKEY,                       XK_grave,  setlayout,      {.v = &layouts[0]} },
	{ MODKEY,                       XK_t,      setlayout,      {.v = &layouts[1]} },
	{ MODKEY,                       XK_f,      setlayout,      {.v = &layouts[2]} },
	{ MODKEY|ShiftMask,             XK_f,      setlayout,      {.v = &layouts[3]} },
	{ MODKEY,                       XK_r,      quit,           {.i = 1 } },
	{ MODKEY|ShiftMask,             XK_q,      killclient,     {0} },
	TAGKEYS(                        XK_1,                      0)
	TAGKEYS(                        XK_2,                      1)
	TAGKEYS(                        XK_3,                      2)
	TAGKEYS(                        XK_4,                      3)
	TAGKEYS(                        XK_5,                      4)
	TAGKEYS(                        XK_6,                      5)
	TAGKEYS(                        XK_7,                      6)
	TAGKEYS(                        XK_8,                      7)
	TAGKEYS(                        XK_9,                      8)
};

/* button definitions */
/* click can be ClkTagBar, ClkLtSymbol, ClkStatusText, ClkWinTitle, ClkClientWin, or ClkRootWin */
static const Button buttons[] = {
	/* click                event mask      button          function        argument */
	{ ClkLtSymbol,          0,              Button1,        setlayout,      {0} },
	{ ClkLtSymbol,          0,              Button3,        setlayout,      {.v = &layouts[2]} },
	{ ClkWinTitle,          0,              Button2,        zoom,           {0} },
	{ ClkStatusText,        0,              Button2,        spawn,          {.v = termcmd } },
	{ ClkClientWin,         MODKEY,         Button1,        movemouse,      {0} },
	{ ClkClientWin,         MODKEY,         Button2,        togglefloating, {0} },
	{ ClkClientWin,         MODKEY,         Button3,        resizemouse,    {0} },
	{ ClkTagBar,            0,              Button1,        view,           {0} },
	{ ClkTagBar,            0,              Button3,        toggleview,     {0} },
	{ ClkTagBar,            MODKEY,         Button1,        tag,            {0} },
	{ ClkTagBar,            MODKEY,         Button3,        toggletag,      {0} },
};
