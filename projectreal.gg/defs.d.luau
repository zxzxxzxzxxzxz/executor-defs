--[=[
    shared closure and loose table shapes
    @note: callbacks and records stay broad where the executor does not model
      a closed field list
]=]

type Closure = ( ...any ) -> ...any

type Loose = { [ string ]: any }

--[=[
    the options and response shapes request returns
    @note: unknown headers and cookies stay open maps
]=]
type RequestOptions = {
      Url: string,
      Method: ( 'GET' | 'POST' | 'PUT' | 'PATCH' | 'DELETE' )?,
      Headers: Loose?,
      Cookies: Loose?,
      Body: string?,
}

type Response = {
      Success: boolean,
      StatusCode: number,
      Body: string,
      StatusMessage: string,
      RawHeaders: string,
      Headers: Loose,
      Cookies: Loose,
}

type DecodeOptions = {
      useNull: boolean?,
      maxDepth: number?,
}

type EncodeOptions = {
      pretty: boolean?,
      useNull: boolean?,
}

type DisassembleOptions = Loose
type DialogOptions = Loose
type SaveInstanceOptions = Loose

--[=[
    objects handed back by real stay closed on known members and loose elsewhere
    @note: a misspelled property is still visible through Loose on window and
      drawing handles
]=]

type RealConnection = {
      Enabled: boolean?,
      ForeignState: boolean?,
      LuaConnection: boolean?,
      Function: Closure?,
      Thread: thread?,
      Disconnect: ( self: RealConnection ) -> (),
}

type RakNetPacketTable = Loose
type RakNetPacket = {
      PacketId: number?,
      Size: number?,
      AsBuffer: buffer?,
      AsString: string?,
      AsArray: { any }?,
      SetData: ( self: RakNetPacket, data: string | buffer | { number } ) -> (),
      Block: ( self: RakNetPacket ) -> (),
}

type RakNetSignalConnection = {
      Disconnect: ( self: RakNetSignalConnection ) -> (),
}

type RealSignalConnection = {
      Disconnect: ( self: RealSignalConnection ) -> (),
}

type RealSignal = {
      Connect: ( self: RealSignal, callback: Closure ) -> RealSignalConnection,
      Once: ( self: RealSignal, callback: Closure ) -> RealSignalConnection,
      Wait: ( self: RealSignal ) -> ...any,
      Fire: ( self: RealSignal, ...any ) -> (),
}

type ImGuiWindow = Loose & {
      destroy: ( self: ImGuiWindow ) -> (),
      Button: ( self: ImGuiWindow, label: string, onClick: Closure ) -> ImGuiWindow,
      Checkbox: ( self: ImGuiWindow, label: string, checked: any, onChange: Closure ) -> ImGuiWindow,
      CollapsingHeader: ( self: ImGuiWindow, label: string, content: Closure ) -> ImGuiWindow,
      ColorPicker: ( self: ImGuiWindow, label: string, red: number?, green: number?, blue: number?, alpha: number?, onChange: Closure ) -> ImGuiWindow,
      InputText: ( self: ImGuiWindow, label: string, text: string?, onChange: Closure ) -> ImGuiWindow,
      SameLine: ( self: ImGuiWindow ) -> ImGuiWindow,
      Separator: ( self: ImGuiWindow ) -> ImGuiWindow,
      SliderFloat: ( self: ImGuiWindow, label: string, value: number, minimum: number, maximum: number, onChange: ( number ) -> () ) -> ImGuiWindow,
      SliderInt: ( self: ImGuiWindow, label: string, value: number, minimum: number, maximum: number, onChange: ( number ) -> () ) -> ImGuiWindow,
      Text: ( self: ImGuiWindow, text: string ) -> ImGuiWindow,
}

type WebSocket = {
      Send: ( self: WebSocket, message: string, isBinary: boolean? ) -> (),
      Close: ( self: WebSocket ) -> (),
}

type FileSystemItem = {
      Name: string?,
      Path: string?,
}

type DrawingObject = Loose & {
      Visible: boolean?,
      ZIndex: number?,
      Transparency: number?,
      Color: Color3?,
      From: Vector2?,
      To: Vector2?,
      Position: Vector2?,
      Size: Vector2?,
      Radius: number?,
      Thickness: number?,
      Filled: boolean?,
      Text: string?,
      Font: number?,
      TextBounds: Vector2?,
      NumSides: number?,
      PointA: Vector2?,
      PointB: Vector2?,
      PointC: Vector2?,
      PointD: Vector2?,
      Destroy: ( self: DrawingObject ) -> (),
      Remove: ( self: DrawingObject ) -> (),
}

--[=[ actors ]=]

--[=[
    returns the Actor Instance associated with a Luau thread. the
      first argument must be a thread. the function reads the
      thread's thread data, requires a Actor reference and a
      positive container count, then reads the associated Actor. if
      the actor weak reference is valid, it is pushed as an
      Instance; otherwise the function returns nil
]=]
declare function getactorfromthread(
   thread: thread
): Instance | nil

--[=[
    returns an array table of live Actor Instances resolved from the
      ScriptContext actor thread list. the function takes no
      arguments. it walks the actor thread list, decrypts each actor
      Lua state, keeps entries that are valid threads, then reads
      each thread's thread data and the associated Actor weak
      reference. only non-expired actor references are pushed as
      Instances. entries without a container, without Actor
      reference, with reference count <= 0, or with an expired actor
      reference are skipped
]=]
declare function getactors(): { Instance }

--[=[
    returns the Actor Instance associated with the current Luau
      thread. the function takes no arguments. it resolves the
      current Luau thread with the same lookup used by
      getactorfromthread: the thread data must exist, Actor
      reference must exist, reference count must be greater than 0,
      and the associated Actor must hold a non-expired weak
      reference. if no valid actor reference is present, the
      function returns nil
]=]
declare function getcurrentactor(): Instance | nil

--[=[
    runs Luau source on a specific Luau thread. extra arguments
      after source are passed to the dispatched source when
      supported. the call returns no values and does not return
      values produced by the dispatched source. runonthread is an
      alias
]=]
declare function run_on_thread(
   thread: thread,
   source: string,
   ...: any
)

--[=[
    returns the BindableEvent for a communication channel ID, or nil
      when no channel exists for that ID
]=]
declare function get_comm_channel(
   channelId: number
): Instance | nil

--[=[
    returns an array table of Luau threads from the actor thread
      list. the function takes no arguments. it reads the actor list
      bounds from ScriptContext, walks each actor state entry,
      decrypts the stored global state into a Luau thread, and
      includes only entries that are valid threads
]=]
declare function getactorthreads(): { thread }

--[=[
    creates a new BindableEvent with Instance.new, stores its
      Instance reference in the communication channel list under a
      numeric channel ID, and returns the ID plus the BindableEvent
      Instance. the channel ID is computed from the current map size
      plus one. if Instance.new("BindableEvent") does not leave a
      object value on the stack, the function raises "Failed to make
      a BindableEvent"
]=]
declare function create_comm_channel(): number | Instance

--[=[
    returns a boolean from the current Luau thread's ScriptContext
      DataModel. the function takes no arguments. it reads the
      current current parallel execution status. if the current
      DataModel returns no DataModel, the function returns false.
      checkparallel is an alias for the same function
]=]
declare function isparallel(): boolean

--[=[
    runs Luau source on the thread associated with a target Actor
      Instance. the first argument must be an Instance whose
      ClassName is Actor, and the second argument must be a
      non-empty source string. extra arguments after source are
      passed to the dispatched source when supported. the call
      returns no values and does not return values produced by the
      dispatched source. runonactor is an alias
]=]
declare function run_on_actor(
   actor: Instance,
   source: string,
   ...: any
)

--[=[
    returns an array table of Luau threads from the actor list whose
      thread data has a Actor reference, reference count is greater
      than 0, and the associated Actor is an expired weak reference.
      the function takes no arguments. it does not return Actor
      Instance values
]=]
declare function getdeletedactors(): Loose


--[=[ cache ]=]

--[=[
    compares the Instance references stored in two Instance object
      values
]=]
declare function compareinstances(
   first: Instance,
   second: Instance
): boolean

--[=[
    pushes a new Instance reference for the same same underlying
      Instance and returns it
]=]
declare function cloneref(
   instance: Instance
): Instance


--[=[ crypt ]=]

--[=[
    decompresses raw LZ4 block bytes with LZ4 block decompression
      and returns raw decompressed bytes as a Lua string
]=]
declare function lz4decompress(
   data: string,
   originalSize?: number
): string

--[=[
    decodes Base64 input with Base64 decoder and returns the decoded
      bytes as a Lua string
]=]
declare function base64_decode(
   data: string
): string

--[=[
    encodes a Lua string's bytes with Base64 encoder, using =
      padding and no line breaks
]=]
declare function base64_encode(
   data: string
): string

--[=[
    compresses Lua string bytes with LZ4 block compression and
      returns the raw compressed bytes as a Lua string
]=]
declare function lz4compress(
   data: string
): string


--[=[ filesystem ]=]

--[=[
    returns an array table of the direct children of an existing
      workspace directory
]=]
declare function listfiles(
   path: string
): Loose

--[=[
    deletes an existing folder inside the workspace recursively with
      recursive folder deletion
]=]
declare function delfolder(
   path: string
)

--[=[
    reads a workspace file, compiles its contents with the Luau
      compiler, and returns the loaded Luau function without
      executing it
]=]
declare function loadfile(
   path: string,
   chunkName?: string
): Closure | nil | string | nil

--[=[
    opens a Windows file-open dialog with Windows file picker with
      multi-select enabled and returns the selected files as file
      item values
]=]
declare function openfilesdialog(
   options?: DialogOptions
): { FileSystemItem } | nil

--[=[
    creates a directory inside the workspace with recursive folder
      creation, including missing parent directories
]=]
declare function makefolder(
   path: string
)

--[=[
    reads an existing regular file inside the workspace in binary
      mode and returns its bytes as a Lua string
]=]
declare function readfile(
   path: string
): string

--[=[
    deletes an existing regular file inside the workspace
]=]
declare function delfile(
   path: string
)

--[=[
    copies an existing regular workspace file into
      ExtraContent/<hwid>/ and returns an rbxasset:// string for the
      copied asset path
]=]
declare function getcustomasset(
   path: string
): string

--[=[
    opens a Windows folder picker with Windows file picker with
      folder selection mode and returns the selected folder as a
      file item
]=]
declare function openfolderdialog(
   options?: DialogOptions
): FileSystemItem | nil

--[=[
    returns whether a path resolved inside the workspace exists and
      is a directory
]=]
declare function isfolder(
   path: string
): boolean

--[=[
    opens a Windows save dialog with Windows save dialog, writes the
      provided Lua string bytes to the selected path, and returns
      the saved file as a file item
]=]
declare function savefiledialog(
   content: string,
   options?: DialogOptions
): FileSystemItem | nil

--[=[
    returns whether a path resolved inside the workspace exists and
      is a regular file
]=]
declare function isfile(
   path: string
): boolean

--[=[
    writes Lua string bytes to a file inside the workspace, creating
      missing parent directories and replacing the file contents if
      the file already exists
]=]
declare function writefile(
   path: string,
   content: string
)

--[=[
    opens a Windows file-open dialog with Windows file picker and
      returns the selected file as a file item
]=]
declare function openfiledialog(
   options?: DialogOptions
): FileSystemItem | nil

--[=[
    appends raw Lua string bytes to a workspace file using binary
      append mode. the file may be created if its parent folder
      exists
]=]
declare function appendfile(
   path: string,
   data: string
)


--[=[ console ]=]

--[=[
    hides the current Windows console window . the function does not
      call console detachment, so it does not detach from or destroy
      the console. if no console window exists, the call returns
      without doing anything
]=]
declare function rconsolehide()

--[=[
    shows the current Windows console window . the function does not
      allocate a console. if no console window exists, the call
      returns without doing anything
]=]
declare function rconsoleshow()

--[=[
    clears the current Windows console screen buffer when a console
      window exists. if no console window exists, the call returns
      without doing anything
]=]
declare function rconsoleclear()

--[=[
    allocates a Windows console for the process when no console
      window exists. if a console window already exists, the call
      returns without doing anything. the function redirects stdout
      to console output and stdin to console input after allocation
]=]
declare function rconsolecreate()

--[=[
    writes zero or more values to the current Windows console with
      stdout without changing the console text attribute. Values are
      converted to strings and separated with tabs. the function
      does not add a newline. if no console window exists, the call
      returns without converting or writing anything
]=]
declare function rconsoleprint(
   ...: any
)

--[=[
    clears the current Windows console screen buffer, hides the
      console window, and detaches the process from the console from
      the console. if no console window exists, the call returns
      without doing anything
]=]
declare function rconsoledestroy()

--[=[
    writes zero or more values to the current Windows console with
      stdout after setting the console text attribute to error text
      color. Values are converted to strings, separated with tabs,
      and the text attribute is set to default console text color
      afterward. if no console window exists, the call returns
      without converting or writing anything
]=]
declare function rconsoleerr(
   ...: any
)

--[=[
    waits for one line of input from the current Windows console and
      returns it without the ending newline. if no console window
      exists, the call returns no values
]=]
declare function rconsoleinput(): string

--[=[
    sets the current Windows console window title . the first
      argument must be a string and is checked before the console
      existence check. if no console window exists after the string
      check succeeds, the call returns without doing anything
]=]
declare function rconsolename(
   text: string
)

--[=[
    writes zero or more values to the current Windows console using
      the warning text color, then restores the normal console text
      color. Values are converted to strings and separated with
      tabs. if no console window exists, the call returns without
      writing anything
]=]
declare function rconsolewarn(
   ...: any
)

--[=[
    writes zero or more values to the current Windows console with
      stdout after setting the console text attribute to info text
      color. Values are converted to strings, separated with tabs,
      and the text attribute is set to default console text color
      afterward. if no console window exists, the call returns
      without converting or writing anything
]=]
declare function rconsoleinfo(
   ...: any
)


--[=[ drawing ]=]

--[=[
    assigns value to object[property]. For Drawing object, this uses
      the same Drawing property assignment as direct property
      assignment. Unknown Drawing properties are ignored, and
      destroyed Drawing objects are not changed. the third argument
      must be present. the Drawing API registers this API only when
      the required rendering environment is active is true; when
      that check is false, the initializer returns before creating
      these globals
]=]
declare function setrenderproperty(
   object: any,
   property: any,
   value: any
)

--[=[
    returns the result of indexing the first argument with the given
      property key. For Drawing object, this uses the same Drawing
      property lookup as object[property], so unknown properties and
      destroyed Drawing objects return nil. the Drawing API
      registers this API only when the required rendering
      environment is active is true; when that check is false, the
      initializer returns before creating these globals
]=]
declare function getrenderproperty(
   object: any,
   property: any
): any

--[=[
    returns whether the value is object with the Drawing object
      type. This is a methods check only; it does not check whether
      the underlying Drawing object is still active, tracked, or
      destroyed. the Drawing API registers this API only when the
      required rendering environment is active is true; when that
      check is false, the initializer returns before creating these
      globals
]=]
declare function isrenderobj(
   object: any
): boolean

--[=[
    clears Real's global Drawing object list. Each tracked Drawing
      object is marked as destroyed, image resources are released
      when present, and the object list is emptied. Existing Lua
      references to cleared Drawing objects may still exist, but the
      objects are no longer considered active Drawing objects. the
      Drawing API registers this API only when the required
      rendering environment is active is true; when that check is
      false, the initializer returns before creating these globals
]=]
declare function cleardrawcache()


--[=[ input ]=]

--[=[
    sends a key down event followed by a key up event when the
      Roblox window is active. the keyCode argument is checked as a
      Lua number, and sent with keyboard input with
      KEYEVENTF_SCANCODE. if isrbxactive would be false, the
      function returns without sending input
]=]
declare function keyclick(
   keyCode: number
)

--[=[
    sends a key down event when the Roblox window is active. the
      keyCode argument is checked as a Lua number, and sent with
      keyboard input with KEYEVENTF_SCANCODE. This function does not
      send a key up event. if isrbxactive would be false, the
      function returns without sending input
]=]
declare function keypress(
   keyCode: number
)

--[=[
    sends a mouse wheel event when the Roblox window is active. the
      amount argument is checked as a Lua number, and passed
      directly as the dwData value to mouse input with the requested
      mouse action. Real does not normalize the amount or add
      movement data. the function returns nothing and returns
      without sending input when isrbxactive would be false
]=]
declare function mousescroll(
   amount: number
)

--[=[
    sends a right mouse down and right mouse up event when the
      Roblox window is active. the function takes no arguments,
      returns nothing, and returns without sending input when
      isrbxactive would be false
]=]
declare function mouse2click()

--[=[
    sends a key up event when the Roblox window is active. the
      keyCode argument is checked as a Lua number, and sent with
      keyboard input with KEYEVENTF_SCANCODE | KEYEVENTF_KEYUP. This
      function does not send a key down event. if isrbxactive would
      be false, the function returns without sending input
]=]
declare function keyrelease(
   keyCode: number
)

--[=[
    sends a right mouse up event when the Roblox window is active.
      the function takes no arguments, returns nothing, does not
      send a matching right mouse down event, and returns without
      sending input when isrbxactive would be false
]=]
declare function mouse2release()

--[=[
    moves the mouse using Windows absolute mouse input when the
      Roblox window is active. the x and y arguments are checked as
      Lua numbers and converted to an integer. Real treats them as
      coordinates relative to the active foreground window client
      area, adds that client area screen position with
      ClientToScreen, scales them using
      GetSystemMetrics(SM_CXSCREEN/SM_CYSCREEN) - 1 and integer
      math, then calls mouse input with the requested mouse action.
      if isrbxactive would be false, the function returns without
      sending input
]=]
declare function mousemoveabs(
   x: number,
   y: number
)

--[=[
    sends a left mouse up event when the Roblox window is active.
      the function takes no arguments, returns nothing, does not
      send a matching left mouse down event, and returns without
      sending input when isrbxactive would be false
]=]
declare function mouse1release()

--[=[
    sends a right mouse down event when the Roblox window is active.
      the function takes no arguments, returns nothing, does not
      send a matching right mouse up event, and returns without
      sending input when isrbxactive would be false
]=]
declare function mouse2press()

--[=[
    sends a left mouse down and left mouse up event when the Roblox
      window is active. the function takes no arguments, returns
      nothing, and returns without sending input when isrbxactive
      would be false
]=]
declare function mouse1click()

--[=[
    moves the mouse by a relative delta when the Roblox window is
      active. the x and y arguments are checked as Lua numbers and
      converted to an integer, then passed directly to mouse input
      with the requested mouse action as dx and dy. the function
      does not use the requested mouse action, does not perform
      client-area conversion, returns nothing, and returns without
      sending input when isrbxactive would be false
]=]
declare function mousemoverel(
   x: number,
   y: number
)

--[=[
    sends a left mouse down event when the Roblox window is active.
      the function takes no arguments, returns nothing, does not
      send a matching left mouse up event, and returns without
      sending input when isrbxactive would be false
]=]
declare function mouse1press()

--[=[
    returns whether the current foreground window is the Roblox
      window found by Real. Real finds that window by enumerating
      windows for the current process and selecting a window whose
      class name is Roblox window. the function takes no arguments
      and returns false when no foreground window or matching Roblox
      window is available
]=]
declare function isrbxactive(): boolean


--[=[ instances ]=]

--[=[
    returns a new array table containing every object value
      currently stored in the Instance cache. the function takes no
      arguments. it does not filter by Parent, ClassName, DataModel
      fieldship, nil-parent state, or Instance validity beyond
      checking that each registry value is object. entries are
      copied into the returned table at sequential numeric indexes
      starting at 1. the iteration order comes from table iteration
      over the cache and is not sorted by the function
]=]
declare function getinstances(): { Instance }

--[=[
    fires a ClickDetector interaction for the local player. the
      first argument must be an Instance whose ClassName is
      ClickDetector. distance is optional and defaults to 0.
      clickOption is optional, compared case-insensitively, and
      defaults to "mouseclick". Supported options are "mouseclick",
      "rightmouseclick", "mousehoverenter", and "mousehoverleave".
      Click options pass distance as a float to the Roblox click
      helper, while hover options ignore distance. if Players or
      Players.LocalPlayer is not available, the function returns
      without firing anything. an unknown clickOption also results
      in no interaction. the function returns nothing
]=]
declare function fireclickdetector(
   detector: Instance,
   distance?: number,
   clickOption?: "mouseclick" | "rightmouseclick" | "mousehoverenter" | "mousehoverleave"
)

--[=[
    returns game:CoreGui lookup.RobloxGui. the function takes no
      arguments. if CoreGui lookup returns nil, or if RobloxGui on
      that value is nil, the function returns nil. the function does
      not create a container and does not use the cached CoreGui
      value
]=]
declare function gethui(): Instance | nil

--[=[
    triggers a ProximityPrompt with Real's ProximityPrompt trigger.
      the prompt argument must be object with a ClassName field
      equal to "ProximityPrompt". if the value is not object, the
      call raises a type error. if ClassName is missing or not a
      string, it raises "Invalid Instance". if ClassName is not
      "ProximityPrompt", it raises "ProximityPrompt expected". the
      function takes no optional arguments and returns nothing
]=]
declare function fireproximityprompt(
   prompt: Instance
)

--[=[
    fires Real's touch interest event for two BasePart instances.
      the first two arguments must be Instance object and both
      values must pass IsA("BasePart"). the state argument is
      required and must be a number or boolean. when state is a
      number, only 1 becomes true and every other number becomes
      false. when state is a boolean, its boolean value is passed
      through. if either part has no touch data, or the first part
      has no overlap reference, the function returns without firing
      anything. the function returns nothing. the exact begin/end
      meaning of the boolean passed to the helper is: Nicht aus der
      Codebasis verifizierbar
]=]
declare function firetouchinterest(
   partA: Instance,
   partB: Instance,
   state: number | boolean
)

--[=[
    returns true when the Instance reports a NetworkOwnerV3 value
      greater than 2. Errors from reading that hidden property are
      not caught by this function
]=]
declare function isnetworkowner(
   instance: Instance
): boolean

--[=[
    returns a new array table containing cached Instance values
      whose Parent field is nil. the function takes no arguments. it
      does not sort the returned entries
]=]
declare function getnilinstances(): { Instance }

--[=[
    reads a Lua callback function stored in a callback property on
      an Instance. the first argument must be Instance object and
      the second argument must be a string property name. the
      instance reference must be valid. the property name is
      resolved with Roblox property metadata and must refer to a
      property whose type is LUA_CALLBACK. if the property
      descriptor is missing, the property is not LUA_CALLBACK, the
      callback field offset is missing, no callback is stored, the
      LiveLuaRef is missing, the callback belongs to a different Lua
      global state, or the referenced value is not a function, the
      function returns nil. it also checks the async callback field
      fallback when the first callback slot has no callback. the
      function does not update the property
]=]
declare function getcallbackvalue(
   instance: Instance,
   property: string
): Closure | nil


--[=[ reflection ]=]

--[=[
    checks the scriptable flag for a Roblox property on an Instance.
      the function first returns a cached scriptable value when one
      exists for the same instance reference and property name. on a
      cache miss, the property name is resolved with Roblox property
      metadata and the Instance class descriptor. if no descriptor
      exists, or the resolved field is missing or is not a property
      entry, the function returns nil. when a property entry is
      found, it reads scriptable state, stores that value in the
      scriptable override cache for the instance and property, and
      returns the boolean. the function does not change the
      scriptable flag
]=]
declare function isscriptable(
   instance: Instance,
   property: string
): boolean | nil

--[=[
    sets a Roblox property with reflection metadata. the first
      argument must be Instance object, the second argument must be
      a string property name, and the third argument must be
      present. the instance reference must be valid. if the property
      descriptor is missing from Roblox property metadata, the
      function returns nil. if the descriptor exists but does not
      resolve to a property entry, it raises "Not a property". Bool
      values use luaL_checkboolean. Int and SystemAddress values use
      integer type checking, with SystemAddress writing
      RemoteId.PeerId. Float and Double values use number type
      checking. String, SharedString, and BinaryString values use
      string type checking before calling the setter. For other
      property types, the function temporarily calls
      setscriptable(instance, property, true), assigns
      instance[property] = value with normal Lua field assignment,
      then restores the original scriptable state with
      setscriptable(instance, property, isScriptable). on successful
      writes, the return value is a boolean equal to !IsScriptable()
      from before the write
]=]
declare function sethiddenproperty(
   instance: Instance,
   property: string,
   value: any
): boolean | nil

--[=[
    reads a Roblox property with reflection metadata, including
      non-scriptable properties. the first argument must be Instance
      object and the second argument must be a string property name.
      the instance reference must be valid. if the property
      descriptor is missing from Roblox property metadata, the
      function returns only nil. if the descriptor exists but does
      not resolve to a property entry, it raises "Not a property".
      For Bool, Int, Float, Double, String, SystemAddress,
      SharedString, and Vector3 reflection types, the function calls
      the getter and returns the value plus a boolean equal to
      !IsScriptable(). SystemAddress returns RemoteId.PeerId as an
      integer. SharedString returns Content as a string. Vector3
      reads from the instance primitive Size offset and raises
      "can't get value" if the touch data is missing. Other property
      types are read with normal Lua field access after temporarily
      setting the property scriptable flag to true; BinaryString is
      temporarily treated as String for that read. the original
      scriptable flag and BinaryString type are restored before
      returning
]=]
declare function gethiddenproperty(
   instance: Instance,
   property: string
): any | boolean

--[=[
    stores a scriptable override for a Roblox property in the
      scriptable override cache and returns the previous scriptable
      state. the first argument must be Instance object, the second
      argument must be a string property name, and the third
      argument must be boolean. if a cache entry already exists for
      the same instance reference and property name, the cached
      scriptable value is replaced and the old cached value is
      returned. on a cache miss, the property name is resolved with
      Roblox property metadata and the Instance class descriptor. if
      no descriptor exists, or the resolved field is missing or is
      not a property entry, the function returns nil. when a
      property entry is found, the function reads scriptable state,
      stores the requested boolean plus the property reference in
      scriptable override cache, and returns the previous scriptable
      state value. the GameIndexHook and GameNewIndexHook later use
      this cache by temporarily setting the property field
      scriptable flag for a single indexed read or write, then
      restoring the previous field flag
]=]
declare function setscriptable(
   instance: Instance,
   property: string,
   value: boolean
): boolean | nil


--[=[ scripts ]=]

--[=[
    returns an uppercase SHA384 hex digest for the stored bytecode
      string of a Roblox script object. the argument must be object.
      the bytecode behavior accepts ClassName values ModuleScript,
      LocalScript, CoreScript, and Script. For Script, RunContext
      must be Client. if ClassName is missing, the function raises
      "Invalid Instance". if ClassName is not one of the supported
      script classes, it raises "Script expected". if the value is a
      Script with another RunContext, it raises "Expected a Script
      with RunContext set to Client". if the embedded bytecode
      reference is invalid or the stored bytecode length is 8 bytes
      or less, the function returns nil. Otherwise it hashes the
      exact stored bytecode bytes with SHA384 and returns the
      uppercase hex string. the function does not call
      DecompressBytecode and does not hash decompressed bytecode
]=]
declare function getscripthash(
   script: any
): string | nil

--[=[
    returns cached Instance values whose supported reference
      properties point to the provided Instance. the argument must
      be an Instance
]=]
declare function getreferencedby(
   instance: any
): Loose

--[=[
    returns the Script Instance associated with the current Luau
      thread, or nil when no script is associated with it
]=]
declare function getcallingscript(): Instance | nil

--[=[
    returns the decompressed bytecode string for a Roblox script
      object. dumpstring is registered to the same behavior as
      getscriptbytecode, so its behavior is identical. the argument
      must be object. the bytecode behavior accepts ClassName values
      ModuleScript, LocalScript, CoreScript, and Script. For Script,
      RunContext must be Client. if ClassName is missing, the
      function raises "Invalid Instance". if ClassName is not one of
      the supported script classes, it raises "Script expected". if
      the value is a Script with another RunContext, it raises
      "Expected a Script with RunContext set to Client". if the
      embedded bytecode reference is invalid or the stored bytecode
      length is 8 bytes or less, the function returns nil. Otherwise
      it decompresses the stored bytecode with DecompressBytecode
      and returns the resulting bytes as a Luau string. Hash
      mismatch, too-short compressed data, or ZSTD decompression
      errors are returned as their error text bytes by
      DecompressBytecode rather than being raised here
]=]
declare function dumpstring(
   script: any
): string | nil

--[=[
    returns instances from the Instance cache table whose ClassName
      field exactly matches the requested string. the first argument
      is required to be a string. an empty string raises "ClassName
      required". the function creates a new array table, iterates
      the cache stored under Instance cache, keeps only values whose
      Lua type is object, reads each object value's ClassName field,
      and compares it with strcmp against the requested className.
      matches are inserted sequentially starting at index 1. the
      match is exact and case-sensitive. the function does not use
      IsA, does not include subclasses, does not walk descendants,
      does not filter by Parent, and does not sort the result.
      getinstancesofclass is an alias for the same function
]=]
declare function getinstancesbyclass(
   className: string
): Loose

--[=[
    returns the Lua thread associated with a script object when Real
      can find one. the argument must be object. the function reads
      the value's ClassName field and raises "not a valid Instance"
      if that field is not a string. accepted ClassName values are
      Script, LocalScript, and ModuleScript; any other value raises
      "Script expected". it first checks Real's ScriptThreadCache by
      the script reference. on a cache hit, it returns the cached
      Luau thread as a thread. on a cache miss, Script values must
      have RunContext Client or the function raises "Expected a
      Script with RunContext set to Client". it then walks the live
      Luau thread list, follows each thread node's first weak thread
      reference to LiveLuaRef, skips missing thread data or expired
      Script stored references, and compares each script reference
      with the requested script. if it finds a match, it returns
      that Luau thread as a thread. if no match is found, it returns
      nil
]=]
declare function getscriptthread(
   script: any
): thread | nil

--[=[
    returns a new array table of unique script Instances taken from
      live Lua threads. the function takes no arguments. it walks
      the live Luau thread list, reads each thread node, skips
      entries without a thread node, without a weak thread ref,
      without LiveLuaRef, without a Lua state, without object, or
      with an expired Script stored reference. For each remaining
      thread, it locks scriptThread->object->Script(), deduplicates
      by the script reference, pushes the Instance with Instance
      cache, and inserts it at sequential array indexes starting at
      1. the function does not scan the DataModel, does not check
      ClassName, and does not sort the result
]=]
declare function getrunningscripts(): Loose

--[=[
    returns script object values currently present in the Instance
      cache. the function takes no arguments. it iterates the cache
      stored under the Instance cache and only considers entries
      whose value is object. it reads each value's ClassName field
      with optional string handling. LocalScript and ModuleScript
      entries are included. Script entries are included only when
      their RunContext offset equals CLIENT or PLUGIN. Other
      ClassName values, entries without a string ClassName, and
      CoreScript entries are skipped. the result is a sequential
      Luau table. the function does not traverse the DataModel and
      does not guarantee sorted order
]=]
declare function getscripts(): { Instance }

--[=[
    loads the stored bytecode for a supported Roblox script Instance
      and returns it as a Lua closure. Returns nil when usable
      bytecode is not available
]=]
declare function getscriptclosure(
   script: any
): Closure | nil

--[=[
    compiles a Luau source string and returns the loaded function.
      if loading fails, it returns nil and an error message. the
      returned function is not executed automatically
]=]
declare function loadstring(
   source: string,
   chunkName?: string
): Closure | nil | string | nil

--[=[
    returns the environment table associated with a ModuleScript.
      the argument must be a ModuleScript object. Invalid objects
      raise "Invalid Instance", non-ModuleScript objects raise
      "ModuleScript expected", and ModuleScripts without an
      available thread raise "invalid thread". the function does not
      accept Script or LocalScript; use getsenv for those cases
]=]
declare function getmenv(
   moduleScript: any
): Loose

--[=[
    returns the environment table associated with a LocalScript,
      Script, or ModuleScript. Unsupported script objects or scripts
      without an available thread raise the same errors as the
      underlying script lookup
]=]
declare function getsenv(
   script: any
): Loose

--[=[
    decompiles a Roblox script and returns the generated source text
      when bytecode is available. the argument must be a supported
      script Instance. if usable bytecode is not available, the
      function returns nil
]=]
declare function decompile(
   script: any
): string | nil

--[=[
    returns the decompressed bytecode string for a Roblox script
      object. getscriptbytecode is registered to the same behavior
      as dumpstring, so its behavior is identical. the argument must
      be object. the bytecode behavior accepts ClassName values
      ModuleScript, LocalScript, CoreScript, and Script. For Script,
      RunContext must be Client. if ClassName is missing, the
      function raises "Invalid Instance". if ClassName is not one of
      the supported script classes, it raises "Script expected". if
      the value is a Script with another RunContext, it raises
      "Expected a Script with RunContext set to Client". if the
      embedded bytecode reference is invalid or the stored bytecode
      length is 8 bytes or less, the function returns nil. Otherwise
      it decompresses the stored bytecode with DecompressBytecode
      and returns the resulting bytes as a Luau string. Hash
      mismatch, too-short compressed data, or ZSTD decompression
      errors are returned as their error text bytes by
      DecompressBytecode rather than being raised here
]=]
declare function getscriptbytecode(
   script: any
): string | nil

--[=[
    returns a new array table containing live entries from loaded
      module list. the optional excludeCore argument is read with
      optional boolean handling and defaults to true when omitted or
      nil. if excludeCore is true, entries whose instance is a
      descendant of core packages or CoreGui are skipped. Expired
      weak entries and locked stored references without a value are
      skipped. the function pushes each remaining entry with
      Instance cache at sequential array indexes starting at 1. the
      function does not check ClassName, does not sort the result,
      and does not walk the DataModel
]=]
declare function getloadedmodules(
   excludeCore?: boolean
): Loose


--[=[ signals ]=]

--[=[
    returns an array table of argument info from an RBXScriptSignal
      signature. it does not return captured runtime argument values
]=]
declare function getsignalargumentsinfo(
   signal: RBXScriptSignal
): {
      [ number ]: {
            Name: string,
            Type: string,
      },
}

--[=[
    returns a new array table with the six static whitelist entries
      defined by the function: OnClientEvent/RemoteEvent,
      OnServerEvent/RemoteEvent, OnClientInvoke/RemoteFunction,
      OnServerInvoke/RemoteFunction,
      OnClientEventUnreliable/UnreliableRemoteEvent, and
      OnServerEventUnreliable/UnreliableRemoteEvent. Each entry is a
      table with Event and Parent string fields. the function takes
      no arguments and does not inspect the current game state
]=]
declare function getsignalwhitelist(): Loose

--[=[
    invokes the replication path for an RBXScriptSignal. the
      function reads the signal signature, converts provided Lua
      arguments into Roblox signal values for each signature type,
      truncates extra Lua arguments beyond the signature length,
      then calls the owning instance event invocation function
]=]
declare function replicatesignal(
   signal: RBXScriptSignal,
   ...: any
)

--[=[
    returns connection objects for an RBXScriptSignal. the first
      argument must be a valid RBXScriptSignal
]=]
declare function getconnections(
   signal: RBXScriptSignal
): {RealConnection}

--[=[
    checks whether an RBXScriptSignal is legal to send with the
      current NetworkClient replication layer. the function
      validates the first argument as RBXScriptSignal, reads the
      signal's source instance and event descriptor, then returns
      the boolean result of replication layer signal replication
      validation. if the resolved replication layer reference is 0,
      it returns false. extra arguments are not read. This function
      only checks the signal and does not fire or replicate it. the
      whitelist table returned by getsignalwhitelist is not used by
      this code path
]=]
declare function cansignalreplicate(
   signal: RBXScriptSignal
): boolean

--[=[
    returns an array table of type names read from an
      RBXScriptSignal event descriptor signature. the first argument
      must be object whose Luau type name is RBXScriptSignal. the
      function reads the signal's event descriptor, walks the
      signature slots with the Real's argument stride, reads each
      argument type reference, and pushes the resolved type name
      string for each slot. it does not return captured runtime
      argument values. if the signature cannot be read or no entries
      are pushed, the returned table contains one fallback entry:
      "Variant"
]=]
declare function getsignalarguments(
   signal: RBXScriptSignal
): { string }

--[=[
    runs the local connections for an RBXScriptSignal with the
      provided arguments. the first argument must be a valid signal.
      Invalid signal values raise an error
]=]
declare function firesignal(
   signal: RBXScriptSignal,
   ...: any
)


--[=[ closures ]=]

--[=[
    creates and returns a separate function value for the function
      passed as the first argument. the argument must be a function
]=]
declare function clonefunction(
   func: Closure
): Closure

--[=[
    replaces the behavior of a target function with a replacement
      function and returns a callable copy of the original behavior.
      Both arguments must be functions
]=]
declare function hookfunction(
   target: Closure,
   replacement: Closure
): Closure

--[=[
    returns whether a function, or the function at a stack level, is
      marked as hidden. target must be a function or stack level
      number. Invalid stack levels raise "Level out of range".
      isstackhidden is an alias
]=]
declare function ishiddenstack(
   target: Closure | number
): boolean

--[=[
    finds the named metamethod on a value and replaces that
      metamethod function with the provided replacement. the
      metamethod name must be a string and the replacement must be a
      function
]=]
declare function hookmetamethod(
   object: any,
   metamethod: string,
   replacement: Closure
): Closure

--[=[
    returns whether the provided function is a Lua closure. the
      argument must be a function; passing a non-function raises a
      type error. isluaclosure is an alias
]=]
declare function islclosure(
   func: Closure
): boolean

--[=[
    returns a C closure for the provided function. if the function
      is already a C closure, the same function is returned. Passing
      a non-function raises a type error
]=]
declare function newcclosure(
   func: Closure,
   debugName?: string
): Closure

--[=[
    returns whether the provided function is a C closure. the
      argument must be a function; passing any other type raises a
      type error. the function does not inspect executor ownership,
      source, bytecode, or upvalues
]=]
declare function iscclosure(
   func: Closure
): boolean

--[=[
    returns whether the provided function is a newcclosure-created C
      closure. the first argument must be a function; passing a
      non-function raises a type error. Documented usage is a single
      function argument; extra arguments are not part of the
      supported signature
]=]
declare function isnewcclosure(
   func: Closure
): boolean

--[=[
    restores a hooked function, or replaces one function with
      another when two function arguments are provided. the first
      argument must be a function
]=]
declare function restorefunction(
   firstFunction: Closure,
   secondFunction?: Closure
)

--[=[
    returns a Luau closure that calls the provided function. the
      first argument must be a function
]=]
declare function newlclosure(
   func: Closure,
   debugName?: string
): Closure

--[=[
    returns whether the provided function currently has a hook
      record. the argument must be a function
]=]
declare function isfunctionhooked(
   func: Closure
): boolean

--[=[
    returns whether the provided function is classified as
      executor-owned. the argument must be a function. the function
      does not inspect source text, debug names, bytecode hashes, or
      call stack ownership
]=]
declare function isexecutorclosure(
   func: Closure
): boolean

--[=[
    marks or unmarks a function, or the function at a stack level,
      as hidden. target must be a function or stack level number.
      hidden defaults to true. Invalid stack levels raise "Level out
      of range". setstackhidden is an alias
]=]
declare function sethiddenstack(
   target: Closure | number,
   hidden?: boolean
)

--[=[
    compares two function values by their function identity. Both
      arguments must be functions. the function returns the boolean
      result of function identity(L, 1) == function identity(L, 2).
      it does not compare function bytecode, source, behavior,
      hashes, upvalues, or newcclosure mappings. comparefunction is
      an alias for the same function
]=]
declare function comparefunctions(
   func1: Closure,
   func2: Closure
): boolean

--[=[
    returns whether the current Luau thread is present in Real
      caller context. the function takes no arguments and pushes the
      boolean result of the current caller context. the function
      does not inspect the Lua call stack or a function object
]=]
declare function checkcaller(): boolean

--[=[
    returns an uppercase SHA384 hex digest derived from a Luau
      function. the argument must be a function, and C closures
      raise "Lua function expected". if no hashable function content
      is available, the function returns nil
]=]
declare function getfunctionhash(
   func: Closure
): string | nil


--[=[ debug ]=]

--[=[
    returns one upvalue from a Lua function or stack level by
      one-based index. Invalid stack levels raise "Level out of
      range", non-Lua functions raise "Lua Function expected",
      indexes below 1 raise "Upvalue index starts at 1", and indexes
      past the available upvalues raise "Upvalue index out of
      range". debug.getupvalue is an alias
]=]
declare function getupvalue(
   target: Closure | number,
   index: number
): any

--[=[
    returns a nested Lua function by one-based index. target must be
      a Lua function or stack level number. Invalid stack levels
      raise "Level out of range", non-Lua functions raise "Lua
      function expected", and indexes outside the nested function
      range raise "index out of bounds". when active is true,
      returns currently live closures for that nested function
      instead. debug.getproto is an alias
]=]
declare function getproto(
   target: Closure | number,
   index: number,
   active?: boolean
): Closure | Loose

--[=[
    returns all nested Lua functions from a Lua function or stack
      level as a one-based array table. Invalid stack levels raise
      "Level out of range", and non-Lua functions raise "Lua
      function expected". debug.getprotos is an alias
]=]
declare function getprotos(
   target: Closure | number
): Loose

--[=[
    replaces one upvalue in a Lua function or stack level by
      one-based index. Invalid stack levels raise "Level out of
      range", non-Lua functions raise "Lua function expected",
      indexes below 1 raise "Upvalue index starts at 1", and indexes
      past the available upvalues raise "Upvalue index is out of
      range". debug.setupvalue is an alias
]=]
declare function setupvalue(
   target: Closure | number,
   index: number,
   value: any
)

--[=[
    returns all upvalues from a Lua function or stack level as a
      one-based array table. Invalid stack levels raise "Level out
      of range", and non-Lua functions raise "Lua function
      expected". debug.getupvalues is an alias
]=]
declare function getupvalues(
   target: Closure | number
): Loose

--[=[
    reads stack slot values from a Lua stack frame. level is
      required and must be a number; it is converted to an integer
      and must be between 0 and the current call stack depth minus
      one. Invalid levels raise "Level out of range". the selected
      frame is L->ci - level, so level 0 refers to the current frame
      in this function. if the selected frame is a C closure, the
      function raises "Lua function expected". index is optional and
      is only used when the second argument is a number; it is
      converted to an integer and must be between 1 and the frame
      stack size. Without a numeric index, the function returns a
      one-based array table containing values from frame->base[0]
      with frame->base[top - 1]. with a numeric index, it returns
      the single value at frame->base[index - 1]. Collectable values
      trigger luaC_threadbarrier before being pushed. debug.getstack
      is exposed with the debug table alias
]=]
declare function getstack(
   level: number,
   index?: number
): Loose | any

--[=[
    returns the current Lua registry table. the function takes no
      arguments and returns the registry table directly
]=]
declare function getreg(): Loose

--[=[
    returns a metadata table for a function or stack level. target
      must be a function or number. Invalid target types raise
      "function or number expected", invalid stack levels raise
      "Level out of range", and unavailable levels raise "invalid
      level". the returned table includes func, nups, source,
      short_src, currentline, what, linedefined, is_vararg,
      numparams, and name. sizep is included only for direct Lua
      function targets. debug.getinfo is an alias
]=]
declare function getinfo(
   target: Closure | number
): Loose

--[=[
    checks whether a numeric stack level is within the current call
      stack range. level is required and must be a number because
      the function calls requires a number. the value is converted
      to an integer. the function returns false when level < 0 or
      level >= the current call stack depth, otherwise true. it does
      not inspect the frame closure and does not raise "Level out of
      range" for invalid numeric levels. validlevel is a global
      alias, and debug.isvalidlevel plus debug.validlevel are
      exposed with the debug table aliases
]=]
declare function isvalidlevel(
   level: number
): boolean

--[=[
    replaces one constant in a Lua function or stack level by
      one-based index. Invalid stack levels raise "Level out of
      range", non-Lua functions raise "Lua function expected",
      indexes below 1 raise "Constant index starts at 1", and
      indexes past the available constants raise "Constant index out
      of range". debug.setconstant is an alias
]=]
declare function setconstant(
   target: Closure | number,
   index: number,
   value: any
)

--[=[
    replaces one stack slot value in a Lua stack frame. level and
      index are required numbers. level must satisfy 0 <= level <
      the current call stack depth; invalid levels raise "Level out
      of range". C closure frames raise "Lua function expected".
      index is one-based and must refer to an existing stack slot;
      invalid indexes raise "Stack index out of range".
      debug.setstack is an alias
]=]
declare function setstack(
   level: number,
   index: number,
   value: any
)

--[=[
    returns one constant from a Lua function or stack level by
      one-based index. target must be a function or stack level
      number. Invalid stack levels raise "Level out of range".
      Non-function and non-number targets raise a type error
      expecting "function or number". C closures raise "Lua function
      expected". Indexes below 1 raise "Constant index starts at 1",
      and indexes past the available constants raise "Constant index
      out of range". Function and table constants are returned as
      nil. debug.getconstant is an alias
]=]
declare function getconstant(
   target: Closure | number,
   index: number
): any | nil

--[=[
    returns constants from a Lua function or stack level as a table
      keyed by one-based constant index. target must be a function
      or stack level number. Invalid stack levels raise "Level out
      of range". Non-function and non-number targets raise a type
      error expecting "function or number". C closures raise "Lua
      function expected". Nil, function, and table constants are
      absent from the returned table. debug.getconstants is an alias
]=]
declare function getconstants(
   target: Closure | number
): Loose


--[=[ environment ]=]

--[=[
    searches live garbage-collected tables or functions that match
      the supplied filters. filterType must be "table" or
      "function". options must be a table
]=]
declare function filtergc(
   filterType: string,
   options: Loose,
   returnOne?: boolean
): Loose | Closure | nil

--[=[
    writes a required string to the Windows clipboard using Roblox
      Studio clipboard data format. the function returns no status
      value, whether the clipboard write succeeds or fails
]=]
declare function setrbxclipboard(
   text: string
)

--[=[
    writes one value to the Windows system clipboard as text. the
      value is converted to a string. the function returns no status
      value, whether the clipboard write succeeds or fails.
      toclipboard is an alias
]=]
declare function setclipboard(
   text: any
)

--[=[
    returns the environment table stored on a Luau thread.
      getstateenv is an alias
]=]
declare function gettenv(
   thread: thread
): Loose

--[=[
    returns the current executor environment table by pushing
      LUA_ENVIRONINDEX. the function takes no arguments, returns
      exactly one value, and has no registered alias. Repository
      call-sites use the returned table to read and write shared
      executor globals such as __siApiCache and saveinstance
]=]
declare function getgenv(): Loose

--[=[
    returns the Roblox global environment table. the function takes
      no arguments and returns exactly one value
]=]
declare function getrenv(): Loose

--[=[
    returns a new table containing the current LUA_GLOBALSINDEX
      values for _G and shared. the function takes no arguments,
      creates a fresh table, assigns _G from LUA_GLOBALSINDEX._G and
      shared from LUA_GLOBALSINDEX.shared, and returns exactly one
      value. it does not return the full global table, and no alias
      is registered for getscriptglobals
]=]
declare function getscriptglobals(): Loose

--[=[
    returns an array table of live Luau garbage-collected objects
      visible to the API. Functions and userdata-like objects are
      included by default. Tables are included only when
      includeTables is true. get_gc_objects is an alias
]=]
declare function getgc(
   includeTables?: boolean
): Loose


--[=[ metatables ]=]

--[=[
    returns the metatable currently attached to a target value, or
      nil when none is present. the function returns exactly one
      value and does not change the target. debug.getmethods is an
      alias for getrawmethods
]=]
declare function getrawmetatable(
   target: any
): Loose | nil

--[=[
    returns whether a table is readonly. the argument must be a
      table, and the function does not change it
]=]
declare function isreadonly(
   target: Loose
): boolean

--[=[
    returns whether the target value has a non-nil raw metafield
      with the requested name. the function does not call the
      metafield, does not invoke __index lookup, and does not change
      readonly state
]=]
declare function hasmetafield(
   target: any,
   field: string
): boolean

--[=[
    sets whether a table is readonly and returns no values
]=]
declare function setreadonly(
   target: Loose,
   readonly: boolean
)

--[=[
    returns the current namecall method string when one is
      available, otherwise nil. the function takes no arguments and
      does not compute a method name from a target object.
      get_namecall_method is an alias
]=]
declare function getnamecallmethod(): string | nil

--[=[
    sets the metatable for a target value and returns the original
      target. metatable must be a table or nil; nil clears the
      metatable. debug.setmethods is an alias for setrawmethods
]=]
declare function setrawmetatable(
   target: any,
   metatable: Loose | nil
): any

--[=[
    marks a table as writable and returns no values
]=]
declare function makewriteable(
   target: Loose
)

--[=[
    returns whether the target value has a metatable. the function
      returns one boolean and does not return or change the
      metatable itself
]=]
declare function hasmetatable(
   target: any
): boolean

--[=[
    returns a raw metafield value from the target metatable. target
      may be any value, and field must be a string. the function
      does not call the metafield, does not invoke __index lookup,
      and returns nil when the metatable or field is missing
]=]
declare function getmetafield(
   target: any,
   field: string
): any | nil

--[=[
    marks a table as readonly and returns no values
]=]
declare function makereadonly(
   target: Loose
)

--[=[
    replaces the current namecall method string when a current
      namecall method exists. the method argument must be a string.
      if no current namecall method exists, the call returns no
      values and does not create one. set_namecall_method is an
      alias
]=]
declare function setnamecallmethod(
   method: string
)


--[=[ threads ]=]

--[=[
    returns whether the supplied Luau thread is tracked as a
      Real-created thread. is_our_thread is an alias
]=]
declare function isourthread(
   thread: thread
): boolean

--[=[
    returns the identity for the current Luau thread, or for the
      first argument when that argument is a thread. Returned
      identities are 1 through 12; other stored values return 0
]=]
declare function getthreadidentity(
   thread?: thread
): number

--[=[
    sets the identity for the current Luau thread, or for a provided
      Luau thread. Identity values are converted to integers and
      clamped to the supported range 0 through 12
]=]
declare function setthreadidentity(
   thread?: thread,
   identity: number
)

--[=[
    returns the Script Instance associated with a Luau thread, or
      nil when no valid script reference is available
]=]
declare function getscriptfromthread(
   thread: thread
): Instance | nil


--[=[ disassembler ]=]

--[=[
    disassembles a Luau function and returns a formatted bytecode
      listing string. Argument 1 must be a function; otherwise a
      type error reports expected function. the closure must be
      valid and must not be a C closure; invalid closures raise
      "invalid closure" and C closures raise "cannot disassemble C
      closure". when an optional second argument is present, the
      function reads Recursive, ShowLines, ShowConstants, and
      StringPreviewMax from it. Boolean option fields override the
      matching defaults, and a numeric StringPreviewMax overrides
      the default string preview length. Indata structureions are
      decoded with the bytecode decoder before formatting. the
      output always has one trailing newline and the function has no
      registered alias
]=]
declare function disassemble(
   callback: Closure,
   options?: DisassembleOptions
): string


--[=[ miscellaneous ]=]

--[=[
    writes zero or more values as an informational message. Values
      are converted to strings and separated with tab characters.
      the function returns no values
]=]
declare function info(
   ...: any
)

--[=[
    shows a Windows message box with text, caption, and numeric
      flags, then returns the integer result code
]=]
declare function messagebox(
   text: string,
   caption: string,
   flags: number
): number

--[=[
    returns Real's executor name as one string
]=]
declare function getexecutorname(): string

--[=[
    queues a source string to run after a later teleport
      initialization. the function returns no values
]=]
declare function queue_on_teleport(
   source: string
)

--[=[
    sets a Roblox fast flag by exact name. accepted value types
      depend on the detected flag type. the function returns true
      after a supported write and false when the flag is missing,
      unsupported, or the value is not accepted
]=]
declare function setfflag(
   name: string,
   value: any
): boolean

--[=[
    sets the FPS cap value and returns no values. Values that are
      non-finite, less than or equal to 0, or greater than 2000 are
      treated as 2000
]=]
declare function setfpscap(
   value: number
)

--[=[
    reads a Roblox fast flag by exact name and returns its value as
      a string. missing or unsupported flags return nil
]=]
declare function getfflag(
   name: string
): string | nil

--[=[
    returns the current FPS cap value represented by Roblox, or 0
      when the value cannot be read
]=]
declare function getfpscap(): number

--[=[
    performs a GET request for game:HttpGet(url, noCache) or
      game:HttpGetAsync(url, noCache) and returns the response body
      string. the URL must pass Real's URL restrictions
]=]
declare function HttpGet(
   context: DataModel,
   url: string,
   noCache?: boolean | number
): string

--[=[
    sends an HTTP or HTTPS request and yields until it completes.
      options must include Url. Method defaults to GET and must be
      GET, POST, PUT, PATCH, or DELETE. Headers, Cookies, and Body
      are optional. Request errors return an error string; completed
      requests return a response table
]=]
declare function request(
   options: RequestOptions
): Response | string

--[=[
    returns two strings: the executor name followed by the executor
      version
]=]
declare function identifyexecutor(): string | string

--[=[
    returns the detected type for a Roblox fast flag as "string",
      "bool", "int", or "unknown". missing or unsupported flags
      return "unknown"
]=]
declare function getfflagtype(
   name: string
): "string" | "bool" | "int" | "unknown"

--[=[
    loads a local Roblox asset and returns a one-item table
      containing the loaded Instance. use the method-call form
      game:GetObjects(asset)
]=]
declare function GetObjects(
   context: DataModel,
   asset: string
): { Instance }

--[=[
    performs a POST request for game:HttpPost(...) or
      game:HttpPostAsync(...) and returns the response body string
      or a request error string. the URL must pass Real's URL
      restrictions
]=]
declare function HttpPost(
   context: DataModel,
   url: string,
   body?: string,
   contentTypeOrCompatibility?: string | number | boolean,
   headersOrContentType?: Loose | string,
   headers?: Loose
): string

--[=[
    returns Real's hardware identifier string
]=]
declare function gethwid(): string

--[=[
    returns Real's executor version as one string
]=]
declare function getexecutorversion(): string

--[=[
    clears Real's queued teleport source strings and returns no
      values. the registered aliases call the same function
]=]
declare function clear_teleport_queue()


--[=[ SaveInstance ]=]

--[=[
    serializes the DataModel or a selected Instance to a Roblox XML
      place or model file and returns the saved path string. the
      root can be passed as the first argument, supplied as
      options.Object, or omitted to use game. FilePath, Path, or
      FileName can select the output name. the function may yield
      while loading the API dump before saving
]=]
declare function saveinstance(
   rootOrOptions?: Instance | SaveInstanceOptions,
   options?: SaveInstanceOptions
): string


--[=[ table APIs ]=]

declare cache: {
      replace: (
         instance: Instance,
         replacement: Instance
      ),
      iscached: (instance: Instance): boolean,
      invalidate: (instance: Instance),
}

declare crypt: {
      encrypt: (
         data: string,
         key: string,
         iv?: string,
         mode?: "CBC" | "ECB" | "CTR" | "AES-CBC" | "AES-ECB" | "AES-CTR"
      ): string | string | nil,
      decrypt: (
         data: string,
         key: string,
         iv: string,
         mode?: "CBC" | "ECB" | "AES-CBC" | "AES-ECB"
      ): string,
      hmac: (
         key: string,
         data: string,
         algorithm?: "sha256" | "sha1" | "sha224" | "sha384" | "sha512" | "md5"
      ): string,
      generatekey: (): string,
      random: (size: number): string,
      generatebytes: (size: number): string,
      hash: (
         data: string,
         algorithm?: "sha256" | "sha1" | "sha224" | "sha384" | "sha512" | "md5" | "sha3-224" | "sha3-256" | "sha3-384" | "sha3-512"
      ): string,
}

declare Drawing: {
      new: (objectType: "Image" | "Line" | "Text" | "Circle" | "Square" | "Quad" | "Triangle"): DrawingObject,
}

declare imgui: {
      create: (title?: string): ImGuiWindow,
      setvsync: (enabled: boolean),
}

declare ImGuiWindow: {
      Separator: (window: ImGuiWindow): ImGuiWindow,
      SliderInt: (
         window: ImGuiWindow,
         label: string,
         value: number,
         minimum: number,
         maximum: number,
         onChange: (number) -> ()
      ): ImGuiWindow,
      destroy: (window: ImGuiWindow),
      ColorPicker: (
         window: ImGuiWindow,
         label: string,
         red?: number,
         green?: number,
         blue?: number,
         alpha?: number,
         onChange: Closure
      ): ImGuiWindow,
      SliderFloat: (
         window: ImGuiWindow,
         label: string,
         value: number,
         minimum: number,
         maximum: number,
         onChange: (number) -> ()
      ): ImGuiWindow,
      Button: (
         window: ImGuiWindow,
         label: string,
         onClick: Closure
      ): ImGuiWindow,
      CollapsingHeader: (
         window: ImGuiWindow,
         label: string,
         content: Closure
      ): ImGuiWindow,
      InputText: (
         window: ImGuiWindow,
         label: string,
         text?: string,
         onChange: Closure
      ): ImGuiWindow,
      Checkbox: (
         window: ImGuiWindow,
         label: string,
         checked: any,
         onChange: Closure
      ): ImGuiWindow,
      Text: (
         window: ImGuiWindow,
         text: string
      ): ImGuiWindow,
      SameLine: (window: ImGuiWindow): ImGuiWindow,
}

declare json: {
      escape: (text: string): string,
      format: (
         json: string,
         encodeOptions?: EncodeOptions,
         decodeOptions?: DecodeOptions
      ): string,
      isObject: (value: any): boolean,
      object: (source?: Loose): Loose,
      decode: (
         json: string,
         options?: DecodeOptions
      ): any,
      encode: (
         value: any,
         options?: EncodeOptions
      ): string,
      type: (value: any): string,
      getPath: (
         object: Loose,
         path: string | Loose,
         defaultValue?: any
      ): any | nil,
      clone: (
         value: any,
         options?: EncodeOptions
      ): any,
      minify: (
         json: string,
         options?: DecodeOptions
      ): string,
      keys: (object: Loose): Loose,
      quote: (text: string): string,
      tryDecode: (
         json: string,
         options?: DecodeOptions
      ): boolean | any | nil | string | nil | number | nil,
      validate: (
         json: string,
         options?: DecodeOptions
      ): boolean | string | nil | number | nil,
      parse: (
         json: string,
         options?: DecodeOptions
      ): any,
      values: (object: Loose): Loose,
      array: (source?: Loose): Loose,
      encodePretty: (
         value: any,
         options?: EncodeOptions
      ): string,
      decodeSafe: (
         json: string,
         options?: DecodeOptions
      ): boolean | any | nil | string | nil | number | nil,
      isArray: (value: any): boolean,
      stringify: (
         value: any,
         options?: EncodeOptions
      ): string,
      unescape: (text: string): string,
      pretty: (
         value: any,
         options?: EncodeOptions
      ): string,
      isNull: (value: any): boolean,
}

declare RakNet: {
      is_enabled: (): boolean,
      add_send_hook: (callback: (packet: RakNetPacket) -> ()): Closure,
      remove_send_hook: (callback: Closure),
      send: (
         packet: string | buffer | { number } | RakNetPacket | RakNetPacketTable,
         priority?: number,
         reliability?: number,
         orderingChannel?: number
      ),
      add_receive_hook: (callback: (packet: RakNetPacket) -> ()): Closure,
      remove_receive_hook: (callback: Closure),
      OnPacketReceive: {
            Connect: ( callback: ( packet: RakNetPacket ) -> () ) -> RakNetSignalConnection,
      },
      OnPacketSend: {
            Connect: ( callback: ( packet: RakNetPacket ) -> () ) -> RakNetSignalConnection,
      },
}

declare RakNetPacket: {
      Block: (packet: RakNetPacket),
      SetData: (
         packet: RakNetPacket,
         data: string | buffer | { number }
      ),
}

declare RakNetSignalConnection: {
      Disconnect: (connection: RakNetSignalConnection),
}

declare RealSignal: {
      Wait: (signal: RealSignal): ...any,
      Once: (
         signal: RealSignal,
         callback: (...any) -> ()
      ): RealSignalConnection,
      Fire: (
         signal: RealSignal,
         ...: any
      ),
      Connect: (
         signal: RealSignal,
         callback: (...any) -> ()
      ): RealSignalConnection,
}

declare RealSignalConnection: {
      Disconnect: (connection: RealSignalConnection),
}

declare Signal: {
      new: (): RealSignal,
}

declare WebSocket: {
      Send: (
         socket: WebSocket,
         message: string,
         isBinary?: boolean
      ),
      connect: (url: string): WebSocket,
      Close: (socket: WebSocket),
      Connect: ( url: string ) -> WebSocket,
}
