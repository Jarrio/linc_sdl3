package sdl3;

import haxe.io.BytesData;
import sdl3.Native;

typedef Size = {w:Int, h:Int};
typedef Area = {x:Int, y:Int, w:Int, h:Int};

/**
	A window handle. Scripts hold and pass it; only host code reads the pointer.

	The handles' pointers are set after construction: a constructor argument of a `cpp.PointerType` to
	an opaque C struct fails to compile, because the generated reflection constructor (`__Create`)
	converts it from Dynamic through a box that needs the full struct.
**/
class Window {
	@:allow(sdl3.SDL) var native:NativeWindow;

	@:allow(sdl3.SDL) public var id(default, null):Int;

	function new() {}
}

class GLContext {
	@:allow(sdl3.SDL) var native:NativeGLContext;

	function new() {}
}

/** A 2D renderer, which simple uses when it can't get a GL context. **/
class Renderer {
	@:allow(sdl3.SDL) var native:NativeRenderer;

	function new() {}
}

class Texture {
	@:allow(sdl3.SDL) var native:NativeTexture;

	function new() {}
}

class Cursor {
	@:allow(sdl3.SDL) var native:NativeCursor;

	function new() {}
}

class DisplayMode {
	public var w:Int;
	public var h:Int;

	/** In Hz; 0 when the display doesn't say. **/
	public var refreshRate:Float;

	public var pixelDensity:Float;

	public function new() {}
}

enum abstract EventType(Int) from Int to Int {
	var Quit = 0x100;
	/** The system switched between light and dark; `getSystemTheme` says which. **/
	var SystemThemeChanged = 0x108;
	var WindowShown = 0x202;
	var WindowHidden = 0x203;
	var WindowExposed = 0x204;
	var WindowResized = 0x206;
	var WindowPixelSizeChanged = 0x207;
	var WindowMinimized = 0x209;
	var WindowRestored = 0x20b;
	var WindowMouseEnter = 0x20c;
	var WindowMouseLeave = 0x20d;
	var WindowFocusGained = 0x20e;
	var WindowFocusLost = 0x20f;
	var WindowCloseRequested = 0x210;
	var WindowDisplayChanged = 0x213;
	var WindowDisplayScaleChanged = 0x214;
	var WindowSafeAreaChanged = 0x215;
	/** Covered wholly by other windows, as far as the system tells (X11, Wayland, macOS); `WindowExposed` ends it. **/
	var WindowOccluded = 0x216;
	var KeyDown = 0x300;
	var KeyUp = 0x301;
	/** An input method's text being composed, not yet committed: `text`, with `editStart` and `editLength`. **/
	var TextEditing = 0x302;
	var TextInput = 0x303;
	/** The on-screen keyboard came up or went away. SDL sends these on Android, iOS, X11 and OpenVR. **/
	var ScreenKeyboardShown = 0x308;
	var ScreenKeyboardHidden = 0x309;
	var MouseMotion = 0x400;
	var MouseButtonDown = 0x401;
	var MouseButtonUp = 0x402;
	var MouseWheel = 0x403;
	var FingerDown = 0x700;
	var FingerUp = 0x701;
	var FingerMotion = 0x702;
	/**
		The system took a touch over (Android's edge back gesture, palm rejection). SDL ends the mouse press it made
		from the touch with an ordinary button release, queued just before this.
	**/
	var FingerCanceled = 0x703;
	/**
		A pinch the system recognised. `PinchUpdate` has `scale`, which isn't the same everywhere, whatever SDL's header
		says: X11 and Wayland measure it from `PinchBegin`, and macOS from the last update.
	**/
	var PinchBegin = 0x710;
	var PinchUpdate = 0x711;
	var PinchEnd = 0x712;
	/**
		Something dragged from another app. `DropBegin` starts it and `DropPosition` follows it over the window with `x`
		and `y`. A `DropFile` or `DropText` comes for each item dropped, with its path or text in `text`, and
		`DropComplete` ends it, with no items before it if the drag left without dropping.
	**/
	var DropFile = 0x1000;
	var DropText = 0x1001;
	var DropBegin = 0x1002;
	var DropComplete = 0x1003;
	var DropPosition = 0x1004;
	/** Ends each batch of events SDL pumps. It isn't input. **/
	var PollSentinel = 0x7f00;
	/** Sent by `SDL.pushUserEvent`. **/
	var User = 0x8000;
}

/**
	One event, filled in by `SDL.pollEvent` or `SDL.waitEventTimeout`. Fields the current type doesn't
	use keep their old values.
**/
class Event {
	public var type:EventType = 0;
	public var windowID:Int = 0;

	/** Key events: the key code (layout-dependent, unaffected by Shift), the scan code, and whether the key is held down or repeating. **/
	public var key:Int = 0;

	public var scancode:Int = 0;
	public var down:Bool = false;
	public var repeat:Bool = false;

	/**
		`TextInput`: the UTF-8 text typed. `TextEditing`: the text being composed, empty when the composition ends.
		`DropFile`: the file's path. `DropText`: the text.
	**/
	public var text:String = null;

	/**
		`TextEditing`: the input method's cursor in `text` (in characters, -1 if it gave none) and the length of the
		part it marked, if any (-1 if none).
	**/
	public var editStart:Int = -1;

	public var editLength:Int = -1;

	/**
		Mouse events: the mouse that sent it. `TOUCH_MOUSE_ID` marks events SDL made from touches. Finger events: the finger,
		with `x` and `y` from 0 to 1 across the window.
	**/
	public var which:Int = 0;

	/** Mouse and drop events: the position in window units. For `MouseWheel`, where the pointer was. **/
	public var x:Float = 0;

	public var y:Float = 0;

	/** Mouse button events: the button and the clicks in a row (2 for a double click). **/
	public var button:Int = 0;

	public var clicks:Int = 0;

	/** `MouseWheel`: the scroll amount, fractional for touchpads. **/
	public var scrollX:Float = 0;

	public var scrollY:Float = 0;

	/** `MouseWheel`: the scroll amount in whole wheel steps, accumulated from fractional scrolling. **/
	public var wheelX:Int = 0;

	public var wheelY:Int = 0;

	/** `MouseWheel`: `WHEEL_NORMAL` (0), or flipped when the system inverts scrolling. **/
	public var direction:Int = 0;

	/** `PinchUpdate`: above 1 moving apart. See `PinchBegin` for what it's measured from. **/
	public var scale:Float = 1;

	/** Window events: for `WindowResized` and `WindowPixelSizeChanged`, the new width and height. **/
	public var data1:Int = 0;

	public var data2:Int = 0;

	/** `User`: the code passed to `SDL.pushUserEvent`. **/
	public var code:Int = 0;

	public function new() {}
}

/**
	The SDL3 calls simple needs. Every function is a real static function, so a `-D scriptable` host
	compiles it and cppia scripts can call it. Constants are inline, so scripts get the values.

	Its C++ name is `sdl3.SDLApi`: as `sdl3.SDL`, hxcpp writes its header to `include/sdl3/SDL.h`,
	which on a file system that ignores case (Windows, macOS) is found in place of SDL's own
	`<SDL3/SDL.h>`.
**/
@:native("sdl3.SDLApi")
class SDL {
	public static inline var INIT_VIDEO = 0x20;

	public static inline var WINDOW_OPENGL = 0x2;
	public static inline var WINDOW_HIDDEN = 0x8;
	public static inline var WINDOW_RESIZABLE = 0x20;
	public static inline var WINDOW_HIGH_PIXEL_DENSITY = 0x2000;

	public static inline var GL_RED_SIZE = 0;
	public static inline var GL_GREEN_SIZE = 1;
	public static inline var GL_BLUE_SIZE = 2;
	public static inline var GL_ALPHA_SIZE = 3;
	public static inline var GL_DOUBLEBUFFER = 5;
	public static inline var GL_STENCIL_SIZE = 7;
	public static inline var GL_CONTEXT_MAJOR_VERSION = 0x11;
	public static inline var GL_CONTEXT_MINOR_VERSION = 0x12;
	public static inline var GL_CONTEXT_PROFILE_MASK = 0x14;
	public static inline var GL_CONTEXT_PROFILE_ES = 0x4;

	public static inline var HINT_MOUSE_DOUBLE_CLICK_RADIUS = "SDL_MOUSE_DOUBLE_CLICK_RADIUS";
	public static inline var HINT_FRAMEBUFFER_ACCELERATION = "SDL_FRAMEBUFFER_ACCELERATION";
	public static inline var HINT_KEYCODE_OPTIONS = "SDL_KEYCODE_OPTIONS";
	public static inline var HINT_MOUSE_FOCUS_CLICKTHROUGH = "SDL_MOUSE_FOCUS_CLICKTHROUGH";
	/**
		The input method UI the app draws itself, set before `init`: "composition" when it draws the text being composed
		from `TextEditing` events (IBus and Fcitx then send it rather than showing it in their own window).
	**/
	public static inline var HINT_IME_IMPLEMENTED_UI = "SDL_IME_IMPLEMENTED_UI";
	public static inline var HINT_VIDEO_ALLOW_SCREENSAVER = "SDL_VIDEO_ALLOW_SCREENSAVER";

	public static inline var TOUCH_MOUSE_ID = -1;
	public static inline var PEN_MOUSE_ID = -2;
	public static inline var WHEEL_NORMAL = 0;

	public static inline var PIXELFORMAT_ARGB8888 = 0x16362004;
	public static inline var TEXTUREACCESS_STREAMING = 1;

	public static inline var BLENDMODE_NONE = 0;
	public static inline var BLENDMODE_BLEND = 1;

	public static inline var TEXTINPUT_TYPE_TEXT = 0;
	public static inline var TEXTINPUT_TYPE_TEXT_NAME = 1;
	public static inline var TEXTINPUT_TYPE_TEXT_EMAIL = 2;
	public static inline var TEXTINPUT_TYPE_TEXT_USERNAME = 3;
	public static inline var TEXTINPUT_TYPE_TEXT_PASSWORD_HIDDEN = 4;
	public static inline var TEXTINPUT_TYPE_TEXT_PASSWORD_VISIBLE = 5;
	public static inline var TEXTINPUT_TYPE_NUMBER = 6;
	public static inline var TEXTINPUT_TYPE_NUMBER_PASSWORD_HIDDEN = 7;
	public static inline var TEXTINPUT_TYPE_NUMBER_PASSWORD_VISIBLE = 8;

	public static inline var CAPITALIZE_NONE = 0;
	public static inline var CAPITALIZE_SENTENCES = 1;
	public static inline var CAPITALIZE_WORDS = 2;
	public static inline var CAPITALIZE_LETTERS = 3;

	public static inline var SCALEMODE_NEAREST = 0;
	public static inline var SCALEMODE_LINEAR = 1;

	public static inline var SYSTEM_CURSOR_DEFAULT = 0;
	public static inline var SYSTEM_CURSOR_TEXT = 1;
	public static inline var SYSTEM_CURSOR_WAIT = 2;
	public static inline var SYSTEM_CURSOR_CROSSHAIR = 3;
	public static inline var SYSTEM_CURSOR_PROGRESS = 4;
	public static inline var SYSTEM_CURSOR_NWSE_RESIZE = 5;
	public static inline var SYSTEM_CURSOR_NESW_RESIZE = 6;
	public static inline var SYSTEM_CURSOR_EW_RESIZE = 7;
	public static inline var SYSTEM_CURSOR_NS_RESIZE = 8;
	public static inline var SYSTEM_CURSOR_MOVE = 9;
	public static inline var SYSTEM_CURSOR_NOT_ALLOWED = 10;
	public static inline var SYSTEM_CURSOR_POINTER = 11;

	public static inline var KEY_ESCAPE = 0x1b;

	public static inline var SYSTEM_THEME_UNKNOWN = 0;
	public static inline var SYSTEM_THEME_LIGHT = 1;
	public static inline var SYSTEM_THEME_DARK = 2;

	public static function init(flags:Int):Bool {
		if (!Native.init(flags)) {
			return false;
		}
		#if android
		// SDL 3.4's Android event wait pushes a poll sentinel on every pass, and pushing any event wakes the
		// wait, so SDL_WaitEventTimeout spins a CPU core until it times out. Without sentinels it sleeps.
		Native.setEventEnabled(EventType.PollSentinel, false);
		#end
		return true;
	}

	public static function quit():Void {
		Native.quit();
	}

	public static function getError():String {
		return Native.getError().toString();
	}

	/** The linked SDL version, e.g. "3.4.18". **/
	public static function getVersion():String {
		var v = Native.getVersion();
		return '${Std.int(v / 1000000)}.${Std.int(v / 1000) % 1000}.${v % 1000}';
	}

	/**
		Whether the system is set to light or dark: one of the `SYSTEM_THEME_` constants, `SYSTEM_THEME_UNKNOWN` where
		the platform doesn't say (a Linux desktop whose portal has no preference). `SystemThemeChanged` comes when it
		changes. Needs the video subsystem.
	**/
	public static function getSystemTheme():Int {
		return Native.getSystemTheme();
	}

	public static function getCurrentVideoDriver():String {
		var driver = Native.getCurrentVideoDriver();
		return driver == null ? null : driver.toString();
	}

	/** Milliseconds since `init`, as a Float so it crosses into cppia without a 64-bit type. **/
	public static function getTicks():Float {
		var ticks:Float = cast Native.getTicks();
		return ticks;
	}

	/** `name` takes the `HINT_` constants. **/
	public static function setHint(name:String, value:String):Bool {
		return Native.setHint(name, value);
	}

	/** Lets the screen dim, sleep and start its screensaver as the system's settings say. Needs the video subsystem. **/
	public static function enableScreenSaver():Bool {
		return Native.enableScreenSaver();
	}

	/**
		Keeps the screen on while the app runs: no dimming, sleeping or screensaver (on Android, the window's
		KEEP_SCREEN_ON). SDL starts this way unless `HINT_VIDEO_ALLOW_SCREENSAVER` is "1" before `init`.
	**/
	public static function disableScreenSaver():Bool {
		return Native.disableScreenSaver();
	}

	public static function screenSaverEnabled():Bool {
		return Native.screenSaverEnabled();
	}

	// Windows

	/** `flags` takes the `WINDOW_` constants. Returns null on failure; see `getError`. **/
	public static function createWindow(title:String, width:Int, height:Int, flags:Int):Null<Window> {
		var native = Native.createWindow(title, width, height, flags);
		if (native == null) {
			return null;
		}
		var window = @:privateAccess new Window();
		window.native = native;
		window.id = Native.getWindowID(native);
		return window;
	}

	public static function destroyWindow(window:Window):Void {
		Native.destroyWindow(window.native);
	}

	public static function showWindow(window:Window):Bool {
		return Native.showWindow(window.native);
	}

	/** In window units. **/
	public static function setWindowSize(window:Window, width:Int, height:Int):Bool {
		return Native.setWindowSize(window.native, width, height);
	}

	/** In window units, from the top-left of the desktop. **/
	public static function setWindowPosition(window:Window, x:Int, y:Int):Bool {
		return Native.setWindowPosition(window.native, x, y);
	}

	/** Size in window units: points on macOS and iOS, pixels elsewhere. **/
	public static function getWindowSize(window:Window):Size {
		Native.getWindowSize(window.native);
		return {w: Native.outW, h: Native.outH};
	}

	/** Size of the drawable area in pixels. **/
	public static function getWindowSizeInPixels(window:Window):Size {
		Native.getWindowSizeInPixels(window.native);
		return {w: Native.outW, h: Native.outH};
	}

	/**
		How much to scale content in this window, in pixels per dp: the display's content scale (the
		user's 125% or 150%) times the pixel density. 2 on a Retina Mac, 1.5 for 150% on Windows.
	**/
	public static function getWindowDisplayScale(window:Window):Float {
		return Native.getWindowDisplayScale(window.native);
	}

	/** Pixels per window unit: 2 on a Retina Mac, 1 where window units are pixels. **/
	public static function getWindowPixelDensity(window:Window):Float {
		return Native.getWindowPixelDensity(window.native);
	}

	/** The part of the window not covered by notches, rounded corners or system bars, in window units. **/
	public static function getWindowSafeArea(window:Window):Area {
		var rect = new NativeRect();
		Native.getWindowSafeArea(window.native, rect);
		return {x: rect.x, y: rect.y, w: rect.w, h: rect.h};
	}

	/** The display the window is mostly on, or 0 on failure. **/
	public static function getDisplayForWindow(window:Window):Int {
		return cast Native.getDisplayForWindow(window.native);
	}

	/** Whether the point, in desktop coordinates, is on any connected display. **/
	public static function isPointOnDisplay(x:Int, y:Int):Bool {
		return Native.isPointOnDisplay(x, y);
	}

	/** The display whose top-left corner is at the point, in desktop coordinates, or 0 when none starts there. **/
	public static function displayStartingAt(x:Int, y:Int):Int {
		return Native.displayStartingAt(x, y);
	}

	/** A window position that centres the window on the display (SDL_WINDOWPOS_CENTERED_DISPLAY). **/
	public static inline function centredOnDisplay(display:Int):Int {
		return 0x2FFF0000 | display;
	}

	/** The display's current mode, or null on failure. **/
	public static function getCurrentDisplayMode(display:Int):Null<DisplayMode> {
		if (!Native.getCurrentDisplayMode(display)) {
			return null;
		}
		var mode = new DisplayMode();
		mode.w = Native.outW;
		mode.h = Native.outH;
		mode.refreshRate = Native.outRefreshRate;
		mode.pixelDensity = Native.outPixelDensity;
		return mode;
	}

	// OpenGL

	/** `attr` takes the `GL_` constants. Call before creating the window. **/
	public static function glSetAttribute(attr:Int, value:Int):Bool {
		return Native.glSetAttribute(cast attr, value);
	}

	/** Creates the context and makes it current. Returns null on failure; see `getError`. **/
	public static function glCreateContext(window:Window):Null<GLContext> {
		var native = Native.glCreateContext(window.native);
		if (native == null) {
			return null;
		}
		var context = @:privateAccess new GLContext();
		context.native = native;
		return context;
	}

	public static function glDestroyContext(context:GLContext):Bool {
		return Native.glDestroyContext(context.native);
	}

	public static function glSetSwapInterval(interval:Int):Bool {
		return Native.glSetSwapInterval(interval);
	}

	public static function glSwapWindow(window:Window):Bool {
		return Native.glSwapWindow(window.native);
	}

	// Events

	/** Fills `event` with the next pending event. Returns false when there are none. **/
	public static function pollEvent(event:Event):Bool {
		var e = new NativeEvent();
		if (!Native.pollEvent(e)) {
			return false;
		}
		fillEvent(event, e);
		return true;
	}

	/** Waits up to `timeoutMs` for an event and fills `event` with it. Returns false on timeout. **/
	public static function waitEventTimeout(event:Event, timeoutMs:Int):Bool {
		var e = new NativeEvent();
		if (!Native.waitEventTimeout(e, timeoutMs)) {
			return false;
		}
		fillEvent(event, e);
		return true;
	}

	/** Whether an event of `type` is waiting in the queue, without taking it out or pumping new ones. **/
	public static function hasEvent(type:EventType):Bool {
		return Native.hasEvent(type);
	}

	/** Queues a `User` event carrying `code`, which wakes `waitEventTimeout`. Safe from any thread. **/
	public static function pushUserEvent(code:Int):Bool {
		return Native.pushUserEvent(code);
	}

	// Files

	/** All of `file`, a path or on Android a `content://` address. Returns null on failure; see `getError`. **/
	public static function loadFile(file:String):BytesData {
		return Native.loadFile(file);
	}

	/** Writes the first `length` bytes of `data` over `file`, a path or on Android a `content://` address. **/
	public static function saveFile(file:String, data:BytesData, length:Int):Bool {
		return Native.saveFile(file, data, length);
	}

	// File dialogs

	public static inline var FILE_DIALOG_OPEN = 0;
	public static inline var FILE_DIALOG_SAVE = 1;
	public static inline var FILE_DIALOG_FOLDER = 2;

	/**
		Shows the system's file dialog of `kind` (the `FILE_DIALOG_` constants) over `window` and returns at once. A
		`User` event with `code` comes once it's answered, then `nextFileDialog` finds `id`. `filters` has each filter's
		name and pattern, a line each, as in "Images\npng;jpg\nAll\n*", and is ignored for a folder; `many` is ignored for
		saving. An empty `location` lets the system choose.
	**/
	public static function showFileDialog(kind:Int, id:Int, code:Int, window:Window, filters:String, location:String, many:Bool):Void {
		Native.showFileDialog(kind, id, code, window.native, filters, location, many);
	}

	/**
		Moves on to the next dialog that's been answered and returns the `id` it was shown with, or -1 for none. Its answer
		can be read until the next call, which must follow to free it.
	**/
	public static function nextFileDialog():Int {
		return Native.nextFileDialog();
	}

	/** Why the dialog couldn't be shown, or null if it was: no paths and no error means it was cancelled. **/
	public static function fileDialogError():String {
		return Native.fileDialogFailed() ? Native.fileDialogError().toString() : null;
	}

	/** The paths chosen. A cancel through `zenity` comes as one empty path, which goes. **/
	public static function fileDialogPaths():Array<String> {
		var paths = [for (i in 0...Native.fileDialogPathCount()) Native.fileDialogPath(i).toString()];
		return paths.filter(path -> path != "");
	}

	// Inlined into pollEvent and waitEventTimeout, so no generated wrapper has to pass a NativeEvent around.
	extern inline static function fillEvent(event:Event, e:NativeEvent):Void {
		event.type = cast e.type;
		switch (event.type) {
			case KeyDown | KeyUp:
				event.windowID = cast e.key.windowID;
				event.key = cast e.key.key;
				event.scancode = e.key.scancode;
				event.down = e.key.down;
				event.repeat = e.key.repeat;
			case TextInput:
				event.windowID = cast e.text.windowID;
				event.text = e.text.text.toString();
			case TextEditing:
				event.windowID = cast e.edit.windowID;
				event.text = e.edit.text.toString();
				event.editStart = e.edit.start;
				event.editLength = e.edit.length;
			case MouseMotion:
				event.windowID = cast e.motion.windowID;
				event.which = cast e.motion.which;
				event.x = e.motion.x;
				event.y = e.motion.y;
			case MouseButtonDown | MouseButtonUp:
				event.windowID = cast e.button.windowID;
				event.which = cast e.button.which;
				event.button = e.button.button;
				event.down = e.button.down;
				event.clicks = e.button.clicks;
				event.x = e.button.x;
				event.y = e.button.y;
			case MouseWheel:
				event.windowID = cast e.wheel.windowID;
				event.which = cast e.wheel.which;
				event.scrollX = e.wheel.x;
				event.scrollY = e.wheel.y;
				event.wheelX = e.wheel.integer_x;
				event.wheelY = e.wheel.integer_y;
				event.direction = e.wheel.direction;
				event.x = e.wheel.mouse_x;
				event.y = e.wheel.mouse_y;
			case FingerDown | FingerUp | FingerMotion | FingerCanceled:
				event.windowID = cast e.tfinger.windowID;
				event.which = cast e.tfinger.fingerID;
				event.x = e.tfinger.x;
				event.y = e.tfinger.y;
			case DropFile | DropText:
				event.windowID = cast e.drop.windowID;
				event.text = e.drop.data.toString();
				event.x = e.drop.x;
				event.y = e.drop.y;
			case DropBegin | DropComplete | DropPosition:
				event.windowID = cast e.drop.windowID;
				event.x = e.drop.x;
				event.y = e.drop.y;
			case PinchBegin | PinchUpdate | PinchEnd:
				event.windowID = cast e.pinch.windowID;
				event.scale = e.pinch.scale;
			case User:
				event.code = e.user.code;
			case WindowShown | WindowHidden | WindowExposed | WindowResized | WindowPixelSizeChanged | WindowMinimized | WindowRestored | WindowMouseEnter | WindowMouseLeave | WindowFocusGained | WindowFocusLost | WindowCloseRequested | WindowDisplayChanged | WindowDisplayScaleChanged | WindowSafeAreaChanged | WindowOccluded:
				event.windowID = cast e.window.windowID;
				event.data1 = e.window.data1;
				event.data2 = e.window.data2;
			case _:
		}
	}

	// Keyboard and clipboard

	/** Starts text input (and an on-screen keyboard or IME where there is one) for the window. Off until called. **/
	public static function startTextInput(window:Window):Bool {
		return Native.startTextInput(window.native);
	}

	public static function stopTextInput(window:Window):Bool {
		return Native.stopTextInput(window.native);
	}

	/**
		`startTextInput` for a particular kind of text, which picks the on-screen keyboard: `type` takes the
		`TEXTINPUT_TYPE_` constants, `capitalization` the `CAPITALIZE_` ones (-1 for SDL's default for the type),
		`autocorrect` turns suggestions and corrections on, and `multiline` lets Return start a new line. SDL gives
		these to the keyboard when it shows it; one that's already up keeps the type it had (see `androidInputType`).
	**/
	public static function startTextInputWith(window:Window, type:Int, capitalization:Int, autocorrect:Bool, multiline:Bool):Bool {
		return Native.startTextInputWith(window.native, type, capitalization, autocorrect, multiline);
	}

	/**
		Where text is being entered, in window units, with the caret `cursor` window units from the area's left: input
		methods put their candidate window by it. On Android SDL moves its hidden text view there.
	**/
	public static function setTextInputArea(window:Window, x:Int, y:Int, w:Int, h:Int, cursor:Int):Bool {
		return Native.setTextInputArea(window.native, x, y, w, h, cursor);
	}

	/** Whether the on-screen keyboard is showing for the window. **/
	public static function screenKeyboardShown(window:Window):Bool {
		return Native.screenKeyboardShown(window.native);
	}

	/** Drops the input method's composition (the `TextEditing` text) without committing it. **/
	public static function clearComposition(window:Window):Bool {
		return Native.clearComposition(window.native);
	}

	/**
		The `android.text.InputType` that `startTextInputWith` gives Android's keyboard for these arguments; 0 off
		Android. An app that wants an open keyboard to change type passes it to SDLActivity's `showTextInput`.
	**/
	public static function androidInputType(type:Int, capitalization:Int, autocorrect:Bool, multiline:Bool):Int {
		return Native.androidInputType(type, capitalization, autocorrect, multiline);
	}

	/**
		Sends SDLActivity a command (0x8000 and up), which it hands to its `onUnhandledMessage` on the UI thread,
		with `param` as an Integer. False off Android.
	**/
	public static function sendAndroidMessage(command:Int, param:Int):Bool {
		return Native.sendAndroidMessage(command, param);
	}

	public static function setClipboardText(text:String):Bool {
		return Native.setClipboardText(text);
	}

	public static function hasClipboardText():Bool {
		return Native.hasClipboardText();
	}

	/** The clipboard's text, or "" when there's none. **/
	public static function getClipboardText():String {
		return Native.getClipboardText();
	}

	/**
		Puts `texts` on the clipboard at once, each under the MIME type at the same place in `types`: the same thing as
		"text/plain;charset=utf-8" and "text/html", say, for apps that take either. Plain text also goes under the
		other names the system knows text by. On Android SDL keeps only the plain text, and on Windows only text and
		images.
	**/
	public static function setClipboardTexts(types:Array<String>, texts:Array<String>):Bool {
		return Native.setClipboardTexts(types, texts);
	}

	/** The clipboard's data of MIME type `type` (such as "text/html") as text, or null when it has none. **/
	public static function getClipboardData(type:String):Null<String> {
		return Native.getClipboardData(type);
	}

	/** Whether the clipboard has data of MIME type `type`. **/
	public static function hasClipboardData(type:String):Bool {
		return Native.hasClipboardData(type);
	}

	/** Opens `url` in the system's app for it (a browser, mail, a file's app); false if nothing could. **/
	public static function openURL(url:String):Bool {
		return Native.openURL(url);
	}

	// Cursors

	/** `id` takes the `SYSTEM_CURSOR_` constants. Returns null on failure. **/
	public static function createSystemCursor(id:Int):Null<Cursor> {
		var native = Native.createSystemCursor(id);
		if (native == null) {
			return null;
		}
		var cursor = @:privateAccess new Cursor();
		cursor.native = native;
		return cursor;
	}

	/** Shows `cursor`. SDL doesn't take ownership: destroy the one it replaces when it's no longer shown. **/
	public static function setCursor(cursor:Cursor):Bool {
		return Native.setCursor(cursor.native);
	}

	public static function destroyCursor(cursor:Cursor):Void {
		Native.destroyCursor(cursor.native);
	}

	#if android
	/** The app's private files folder (Android's Context.getFilesDir()), or null on failure. **/
	public static function getAndroidInternalStoragePath():Null<String> {
		var path = Native.getAndroidInternalStoragePath();
		return path == null ? null : path.toString();
	}

	/**
		The app's external files folder (Android's Context.getExternalFilesDir(null)), which Android makes for the app
		if it's missing, or null on failure. Other apps can't read it; adb can, without run-as.
	**/
	public static function getAndroidExternalStoragePath():Null<String> {
		var path = Native.getAndroidExternalStoragePath();
		return path == null ? null : path.toString();
	}
	#end

	// 2D renderer

	/** Returns null on failure; see `getError`. **/
	public static function createRenderer(window:Window):Null<Renderer> {
		var native = Native.createRenderer(window.native);
		if (native == null) {
			return null;
		}
		var renderer = @:privateAccess new Renderer();
		renderer.native = native;
		return renderer;
	}

	public static function destroyRenderer(renderer:Renderer):Void {
		Native.destroyRenderer(renderer.native);
	}

	/** 1 to present in step with the display, 0 for no vsync. **/
	public static function setRenderVSync(renderer:Renderer, vsync:Int):Bool {
		return Native.setRenderVSync(renderer.native, vsync);
	}

	/** The renderer's output size in pixels. **/
	public static function getCurrentRenderOutputSize(renderer:Renderer):Size {
		Native.getCurrentRenderOutputSize(renderer.native);
		return {w: Native.outW, h: Native.outH};
	}

	/** `format` takes `PIXELFORMAT_ARGB8888`, `access` the `TEXTUREACCESS_` constants. Returns null on failure. **/
	public static function createTexture(renderer:Renderer, format:Int, access:Int, width:Int, height:Int):Null<Texture> {
		var native = Native.createTexture(renderer.native, format, access, width, height);
		if (native == null) {
			return null;
		}
		var texture = @:privateAccess new Texture();
		texture.native = native;
		return texture;
	}

	public static function destroyTexture(texture:Texture):Void {
		Native.destroyTexture(texture.native);
	}

	/**
		How the texture is drawn over what's under it: `BLENDMODE_NONE` or `BLENDMODE_BLEND`. A texture with an
		alpha channel starts as `BLENDMODE_BLEND` in SDL3 (SDL2 started with none).
	**/
	public static function setTextureBlendMode(texture:Texture, mode:Int):Bool {
		return Native.setTextureBlendMode(texture.native, mode);
	}

	/** How the texture is sampled when drawn at another size: `SCALEMODE_NEAREST` or `SCALEMODE_LINEAR` (the default). **/
	public static function setTextureScaleMode(texture:Texture, mode:Int):Bool {
		return Native.setTextureScaleMode(texture.native, mode);
	}

	/** Replaces the whole texture with `pixels`, `pitch` bytes per row. **/
	public static function updateTexture(texture:Texture, pixels:BytesData, pitch:Int):Bool {
		return Native.updateTexture(texture.native, pixels, pitch);
	}

	public static function renderClear(renderer:Renderer):Bool {
		return Native.renderClear(renderer.native);
	}

	/** Draws the whole texture over the whole output. **/
	public static function renderTexture(renderer:Renderer, texture:Texture):Bool {
		return Native.renderTexture(renderer.native, texture.native);
	}

	public static function renderPresent(renderer:Renderer):Bool {
		return Native.renderPresent(renderer.native);
	}
}
