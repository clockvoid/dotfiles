import Data.Map.Internal (fromList, union)
import XMonad
import XMonad.Actions.Search
import XMonad.Actions.UpdatePointer
import XMonad.Config.Desktop
import XMonad.Hooks.DynamicLog
import XMonad.Hooks.EwmhDesktops
import XMonad.Hooks.ManageDocks
import XMonad.Hooks.ManageHelpers
import XMonad.Hooks.SetWMName
import XMonad.Hooks.StatusBar (StatusBarConfig, killAllStatusBars, statusBarPropTo, withSB)
import XMonad.Layout.IndependentScreens
import XMonad.Layout.Maximize ()
import XMonad.Layout.NoBorders
import XMonad.Layout.ThreeColumns (ThreeCol (ThreeColMid))
import XMonad.Layout.ToggleLayouts
import XMonad.Prompt
import qualified XMonad.StackSet as W
import XMonad.Util.EZConfig
import XMonad.Util.Loggers (Logger, logTitleOnScreen, logWhenActive)
import XMonad.Util.SpawnOnce (spawnOnce)
import XMonad.Util.Types ()

manageWindowSizeForDev :: ManageHook
manageWindowSizeForDev =
  composeAll
    [ appName =? "com.clockvoid" --> doCenterFloat,
      title =? "Nice Window" --> doCenterFloat,
      title =? "Cell Automaton" --> doCenterFloat
    ]

manageWindowSize :: ManageHook
manageWindowSize =
  composeAll
    [ isFullscreen --> doFullFloat,
      isDialog --> doCenterFloat,
      className =? "Gcr-prompter" --> doCenterFloat <> doRaise,
      className =? "Evolution-alarm-notify" --> doCenterFloat,
      title =? "Picture in picture" --> doFloat,
      title =? "Picture-in-Picture" --> doFloat,
      (className =? "jetbrains-studio" <&&> title =? "Device Manager") --> doFloat,
      (className =? "jetbrains-studio" <&&> title =? "Welcome to Android Studio") --> doFloat,
      (className =? "jetbrains-idea-ce" <&&> title =? "Welcome to IntelliJ IDEA") --> doFloat,
      (className =? "jatbrains-studio" <||> className =? "jetbrains-idea-ce" <||> className =? "jetbrains-idea") <&&> title =? "splash" --> doFloat
    ]

configPath :: [Char]
configPath = "~/.config/xmonad/"

keyMaps :: [([Char], X ())]
keyMaps =
  [ ("M-a", spawn "switch"),
    ("M-p", spawn $ configPath <> "dmenu_gtk-launch"),
    ("M-S-p", spawn "passmenu -fn 'monospace-11' -i -p 'pass'"),
    ("M-S-o", spawn (configPath ++ "passotpmenu -fn 'monospace-11' -i -p 'pass otp'")),
    ("M-S-i", spawn (configPath ++ "passidmenu -fn 'monospace-11' -i -p 'pass id'")),
    ("<Print>", spawn (configPath ++ "screenshot.sh")),
    ("C-<Print>", spawn (configPath ++ "screenshot.sh selectedarea")),
    ("M-<Print>", spawn (configPath ++ "screenshot.sh focusedwindow")),
    ("S-<Print>", spawn (configPath ++ "screenshot.sh clipboard")),
    ("C-S-<Print>", spawn (configPath ++ "screenshot.sh selectedareaclipboard")),
    ("M-S-<Print>", spawn (configPath ++ "screenshot.sh focusedwindowclipboard")),
    ("M-s", spawn "systemctl suspend"),
    ("M-m", spawn (configPath ++ "set_monitor.sh")),
    ("M-g", spawn (configPath ++ "change_glass_setup.sh")),
    ("M-i", spawn (configPath ++ "change_internal_monitor_setup.sh")),
    ("<XF86Display>", spawn (configPath ++ "set_monitor.sh")),
    ("<XF86MonBrightnessDown>", spawn "light -Us 'sysfs/backlight/intel_backlight' 5"),
    ("<XF86MonBrightnessUp>", spawn "light -As 'sysfs/backlight/intel_backlight' 5"),
    ("<XF86AudioMute>", spawn (configPath ++ "toggle_mute.sh")),
    ("<XF86AudioLowerVolume>", spawn (configPath ++ "volume_down.sh")),
    ("<XF86AudioRaiseVolume>", spawn (configPath ++ "volume_up.sh")),
    ("<XF86AudioMicMute>", spawn (configPath ++ "toggle_mic_mute.sh")),
    ("M-<F1>", spawn (configPath ++ "toggle_mute.sh")),
    ("M-<F2>", spawn (configPath ++ "volume_down.sh")),
    ("M-<F3>", spawn (configPath ++ "volume_up.sh")),
    ("M-<F4>", spawn (configPath ++ "toggle_mic_mute.sh")),
    ("M-<F5>", spawn "light -Us 'sysfs/backlight/intel_backlight' 5"),
    ("M-<F6>", spawn "light -As 'sysfs/backlight/intel_backlight' 5"),
    ("M-z", sendMessage $ JumpToLayout "Tall"),
    ("M-x", sendMessage $ JumpToLayout "ThreeCol"),
    ("M-c", sendMessage $ JumpToLayout "Full"),
    ("M-<Up>", spawn "xrandr --output eDP-1 --rotate inverted"),
    ("M-<Down>", spawn "xrandr --output eDP-1 --rotate normal"),
    ("M-<Left>", spawn "xrandr --output eDP-1 --rotate left"),
    ("M-<Right>", spawn "xrandr --output eDP-1 --rotate right"),
    ("M-S-f", spawn "firefox")
  ]
    ++ [("M-f M-" ++ k, promptSearchBrowser searchConfig "firefox" f) | (k, f) <- searchList]

searchConfig :: XPConfig
searchConfig =
  def
    { promptBorderWidth = 0,
      promptKeymap =
        fromList
          [ (,) (controlMask, xK_h) (deleteString Prev),
            (,) (controlMask, xK_c) quit
          ]
          `union` emacsLikeXPKeymap,
      historySize = 0,
      maxComplRows = Just 0,
      height = 22,
      position = Top
    }

appleDeveloper :: SearchEngine
appleDeveloper = searchEngine "apple" "https://developer.apple.com/search/?q="

androidDeveloper :: SearchEngine
androidDeveloper = searchEngine "android" "https://developer.android.com/s/results?q="

kotlinDocs :: SearchEngine
kotlinDocs = searchEngine "kotlin" "https://kotlinlang.org/docs/home.html?s=full&q="

javaDocs :: SearchEngine
javaDocs = searchEngine "java" "https://docs.oracle.com/search/?lang=en&category=java&product=en%2Fjava%2Fjavase%2F17&q="

cambridgeEnglish :: SearchEngine
cambridgeEnglish = searchEngine "english" "https://dictionary.cambridge.org/us/dictionary/english-japanese/"

searchList :: [(String, SearchEngine)]
searchList =
  [ ("d", duckduckgo),
    ("w", wikipedia),
    ("p", arXiv),
    ("a", androidDeveloper),
    ("r", appleDeveloper),
    ("k", kotlinDocs),
    ("j", javaDocs),
    ("e", cambridgeEnglish)
  ]

startup :: X ()
startup = do
  killAllStatusBars
  setWMName "LG3D"
  spawnOnce $ configPath ++ "set_x_preferences.sh"
  spawnOnce "nm-applet"
  spawnOnce "blueman-applet"
  spawnOnce "start-pulseaudio-x11"
  spawnOnce "fcitx5"
  spawnOnce "lxqt-policykit-agent"
  spawnOnce "volume_osd"
  spawnOnce $ configPath ++ "launch_trayer.sh"
  spawn "pkill -x -USR1 picom"
  spawn (configPath ++ "set_wallpaper.sh")

screenTitleL :: ScreenId -> Logger
screenTitleL sid = logWhenActive sid $ do
  mtitle <- logTitleOnScreen sid
  pure $ case fmap (xmobarColor "#ffff00" "") mtitle of
    Just t | not (null t) -> Just t
    _ -> Nothing

isCurrentScreen :: ScreenId -> X Bool
isCurrentScreen screenId = do
  c <- withWindowSet $ return . W.screen . W.current
  return $ screenId == c

dynamicXmobarPP :: Int -> X PP
dynamicXmobarPP screenIndex = do
  isCurrentS <- isCurrentScreen screenId
  pure $
    xmobarPP
      { ppCurrent = (if isCurrentS then (xmobarColor "yellow" "") else (\s -> s)) . wrap "[" "]",
        ppTitle = const "",
        ppLayout = wrap "<" ">",
        ppSep = " ",
        ppExtras = [screenTitleL screenId],
        ppOrder = \o -> case o of
          (ws : l : _ : extras) -> [ws, l, unwords extras]
          _ -> o
      }
  where
    screenId = S $ fromIntegral screenIndex

xmobarBar :: Int -> StatusBarConfig
xmobarBar screenIndex = statusBarPropTo ("_XMONAD_LOG_" <> show screenIndex) ("xmobar -x " <> show screenIndex) (dynamicXmobarPP screenIndex)

main :: IO ()
main = do
  nScreens <- countScreens
  xmonad . withSB (foldMap xmobarBar [0 .. nScreens - 1]) . docks . ewmhFullscreen . ewmh $
    def
      { terminal = "alacritty -e zsh -c \"tmux -q has-session && exec tmux attach-session -d || exec tmux\"",
        borderWidth = 2,
        focusedBorderColor = "#ff5733",
        normalBorderColor = "#000000",
        modMask = mod4Mask,
        manageHook =
          manageDocks
            <+> manageWindowSizeForDev
            <+> manageWindowSize
            <+> manageHook baseConfig,
        layoutHook = avoidStruts . toggleLayouts (noBorders Full) . smartBorders $ Tall 1 (3 / 100) (1 / 2) ||| ThreeColMid 1 (3 / 100) (1 / 2) ||| Full,
        logHook = updatePointer (0.5, 0.5) (0, 0),
        startupHook = startup
      }
      `additionalKeysP` keyMaps
      `removeKeysP` []
  where
    baseConfig = desktopConfig
