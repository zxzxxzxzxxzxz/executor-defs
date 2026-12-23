--[=[
    shared closure and loose table shapes
    @note: callbacks and records stay broad where volt does not model a
      closed field list
]=]

type Closure = ( ...any ) -> ...any

type Loose = { [ string ]: any }

--[=[
    request and response records
    @note: unknown headers stay loose rather than narrowing the response
]=]

type RequestOptions = {
      Url: string,
      Method: string?,
      Headers: Loose?,
      Cookies: Loose?,
      Body: string?,
}

type Response = {
      Success: boolean,
      StatusCode: number,
      StatusMessage: string,
      Headers: Loose,
      Body: string,
}

type DecompilerOptions = Loose
type DecompilerFormatter = Loose
type DisassembleOptions = Loose
type SaveInstanceOptions = Loose
type DialogOptions = Loose

--[=[
    object handles volt exposes outside the closed instance types
=]

type VoltConnection = {
      Connected: boolean,
      Disconnect: ( self: VoltConnection ) -> (),
}

type VoltSignal = {
      Connect: ( self: VoltSignal, callback: Closure ) -> VoltConnection,
      Once: ( self: VoltSignal, callback: Closure ) -> VoltConnection,
      Fire: ( self: VoltSignal, ...any ) -> (),
      Wait: ( self: VoltSignal ) -> ...any,
}

type WebSocket = {
      Send: ( self: WebSocket, message: string, isBinary: boolean? ) -> (),
      Close: ( self: WebSocket ) -> (),
      OnMessage: VoltSignal,
      OnClose: VoltSignal,
}

type LuaStateProxy = {
      Id: number,
      IsActorState: boolean,
      Execute: ( self: LuaStateProxy, source: string ) -> (),
      GetActors: ( self: LuaStateProxy ) -> { Instance },
}

type DrawingFont = {
      GetTextBounds: ( self: DrawingFont, size: number, text: string ) -> Vector2,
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
      Font: number | DrawingFont?,
      TextBounds: Vector2?,
      NumSides: number?,
      PointA: Vector2?,
      PointB: Vector2?,
      PointC: Vector2?,
      PointD: Vector2?,
      Destroy: ( self: DrawingObject ) -> (),
      Remove: ( self: DrawingObject ) -> (),
}

type FileSystemItem = {
      Name: string?,
      Path: string?,
}

--[=[ actors ]=]

--[=[
    if gameState.Id == currentState.Id then print("Running on game
      state") else print("Running on different state") end
]=]
declare function getgamestate(): LuaStateProxy?

--[=[
    for i, actor in ipairs(actors) do print(i, actor:GetFullName())
      end
]=]
declare function getactors(): {Actor}

--[=[
    -- Get all actors for this state local actors =
      state:GetActors() print("Actors in state:", #actors)
]=]
declare function getluastate(actor_or_script: (Actor | LocalScript | ModuleScript | Script)?): LuaStateProxy?

--[=[
    - the channel ID is passed from the main thread to the actor -
      use this inside actors to communicate back to the main thread
]=]
declare function get_comm_channel(id: number): BindableEvent

--[=[
    if actor then print("Running in Actor:", actor:GetFullName())
      else print("Running in the main game state") end
]=]
declare function get_current_actor(): Actor?

--[=[
    - the result reflects the current execution phase - use
      LuaStateProxy.IsActorState when you need to test state
      ownership instead
]=]
declare function isparallel(): boolean

--[=[
    - the Actor must be active - use communication channels to send
      data back - Arguments are passed via varargs (...)
]=]
declare function run_on_actor(
   actor: Actor,
   script: string,
   ...: any
)

--[=[
    local actor = assert(getactors()[1], "No active actor state")
      runonactor(actor, [[ local id = ... local channel =
      getcommchannel(id) channel:Fire("Message received!") ]], id)
]=]
declare function create_comm_channel()

--[=[
    print("Actor states:", #actorStates)
]=]
declare function getactorstates(): {LuaStateProxy}


--[=[ closures ]=]

--[=[
    -- the hooked version adds prefix print("This goes through the
      hook") -- Output: [HOOKED] This goes through the hook
]=]
declare function clonefunction(func: Closure): Closure

--[=[
    return oldNamecall(self, ...) end) )
]=]
declare function hookfunction(
   target: Closure,
   hook: Closure
): Closure

--[=[
    -- Rejected because the function captures prefix.
      hookproto(proto, function(value) return {prefix}: {value} end)
]=]
declare function hookproto(
   proto: ProtoProxy,
   hook: (...any) -> ...any) -> (
)

--[=[
    restoreproto(proto) print(isprotohooked(proto)) -- false
]=]
declare function isprotohooked(proto: ProtoProxy): boolean

--[=[
    | Metamethod | Triggered By | | - | - | | index | Property reads
      (obj.Property) | | newindex | Property writes (obj.Property =
      value) | | namecall | Method calls (obj:Method()) | | tostring
      | tostring(obj) | | eq | Equality comparison (obj1 == obj2) |
]=]
declare function hookmetamethod(
   object: any,
   metamethod: string,
   hook: Closure
): Closure

--[=[
    print(islclosure(test) == not iscclosure(test)) -- true
]=]
declare function islclosure(func: Closure): boolean

--[=[
    - the wrapper is yieldable - it has no upvalues and reports
      errors with C-closure semantics
]=]
declare function newcclosure(
   func: Closure,
   name: string?
): Closure

--[=[
    getcallingscript returns fakescript while test runs
]=]
declare function ) ->(...: any)

--[=[
    -- Wrapped functions become C closures local wrapped =
      newcclosure(myFunc) print(iscclosure(wrapped)) -- true
]=]
declare function iscclosure(func: Closure): boolean

--[=[
    - Hiding hook implementations - Preventing detection via stack
      inspection - Clean stack traces
]=]
declare function setstackhidden(
   funcOrLevel: Closure | number,
   hidden: boolean) -> (
)

--[=[
    print(getValue()) -- original print(isprotohooked(proto)) --
      false
]=]
declare function restoreproto(proto: ProtoProxy) -> ()

--[=[
    - Useful for distinguishing between native C closures and
      wrapped functions - returns false for native C closures like
      print
]=]
declare function isnewcclosure(func: Closure): boolean

--[=[
    - Errors when called with functions that are not hooked. - the
      original function returned by hookfunction remains valid
]=]
declare function restorefunction(func: Closure) -> ()

--[=[
    -- But still works the same wrappedPrint("Hello!") -- Output:
      Hello!
]=]
declare function newlclosure(
   func: Closure,
   debugname?: string
): Closure

--[=[
    - Checking if a function has already been hooked - Avoiding
      double-hooking
]=]
declare function isfunctionhooked(func: Closure): boolean

--[=[
    - - Check if the current call is from Volt's thread - - Check if
      a function is a C closure - - Check if a function is a Luau
      closure
]=]
declare function isexecutorclosure(func: Closure): boolean

--[=[
    ## Example
]=]
declare function checkcaller(): boolean

--[=[
    print(isSha384Hex(firstHash)) -- true print(firstHash ==
      secondHash) -- false
]=]
declare function getfunctionhash(func: Closure): string


--[=[ environment ]=]

--[=[
    - Function filters narrow the result: every supplied criterion
      must match - Constants, Upvalues, and Hash do not apply to C
      closures
]=]
declare function filtergc(
   type: "Closure" | "Loose",
   options: Loose,
   returnOne?: boolean
): any? | {any}

--[=[
    - the registry contains internal Luau objects - Modifying the
      registry can cause undefined behavior - use with caution and
      primarily for reading
]=]
declare function getreg(): Loose

--[=[
    -- Get another thread's environment local thread =
      coroutine.create(function() end) local threadEnv =
      gettenv(thread) print(threadEnv ~= nil) -- true
]=]
declare function gettenv(thread: thread?): Loose?

--[=[
    -- Rest of your script
]=]
declare function getgenv(): Loose

--[=[
    lua -- Check if game modified a global local renv = getrenv() if
      renv.print ~= print then warn("print function was modified!")
      end
]=]
declare function getrenv(): Loose

--[=[
    - the result is scoped to the caller's Luau state - the result
      table has weak values, so a thread can disappear after
      collection if nothing else retains it
]=]
declare function getallthreads(): {thread}

--[=[
    - Without includeTables, only functions are returned - With
      includeTables, tables, userdata, and threads are added to the
      result - Including tables can be slow due to the large number
      of tables in memory - Consider using filtergc for more
      targeted searches
]=]
declare function getgc(includeTables?: boolean): Loose


--[=[ Metatable ]=]

--[=[
    - Always re-lock metatables after modification - Some
      anti-cheats check for unlocked metatables - Works on any Luau
      table, not just metatables
]=]
declare function setreadonly(
   table: Loose,
   readonly: boolean) -> (
)

--[=[
    if isreadonly(mt) then setreadonly(mt, false) -- Now safe to
      modify mt.index = myCustomIndex setreadonly(mt, true) end
]=]
declare function isreadonly(table: Loose): boolean

--[=[
    -- You may need to unlock it first setreadonly(mt, false)
      mt.index = newcclosure(function(self, key) print("Indexing:",
      key) return oldIndex(self, key) end) setreadonly(mt, true)
]=]
declare function getrawmetatable(object: any): Loose?

--[=[
    ## Example
]=]
declare function getnamecallmethod(): string?

--[=[
    - Commonly used to restore the namecall method before calling
      the original namecall function if it was overwritten before -
      setnamecallmethod can be called outside of hooks
]=]
declare function setnamecallmethod(method: string) -> ()

--[=[
    - Most engine-created metatables will contain metatable, when
      present, setmetatable will fail, use setrawmetatable in that
      case
]=]
declare function setrawmetatable<T>(
   object: T,
   metatable: Loose?
): T

--[=[
    - Equivalent to not isreadonly(table) - Useful for checking
      before modifications
]=]
declare function iswritable(table: Loose): boolean

--[=[
    - Equivalent to setreadonly(table, true) - use makewritable to
      reverse
]=]
declare function makereadonly(table: Loose) -> ()

--[=[
    - Equivalent to setreadonly(table, false) - Always re-lock
      metatables after modification
]=]
declare function makewritable(table: Loose) -> ()


--[=[ reflection ]=]

--[=[
    - - Get current identity
]=]
declare function setthreadidentity(identity: number) -> ()

--[=[
    return properties end
]=]
declare function isscriptable(
   object: Object,
   property: string
): boolean

--[=[
    properties that are write-only or cannot be read do not produce
      useful entries in the returned dictionary
]=]
declare function gethiddenproperties(object: Object): Loose

--[=[
    for property, value in pairs(properties) do print(property, "=",
      tostring(value)) end
]=]
declare function getproperties(object: Object): Loose

--[=[
    luau-signature setsimulationradius(...: any) -> ()
]=]
declare function setsimulationradius(...: any)

--[=[
    `sethiddenproperty` changes the selected property and returns
      whether it is normally hidden from scripts
]=]
declare function sethiddenproperty(
   object: Object,
   property: string,
   value: any
): boolean?

--[=[
    local missingValue, missingHidden = gethiddenproperty(part,
      "NotAProperty") print(missingValue, missingHidden) -- nil, nil
]=]
declare function gethiddenproperty(
   object: Object,
   property: string
): any?, boolean?

--[=[
    part:Destroy()
]=]
declare function isnetworkowner(part: BasePart): boolean

--[=[
    -- use local restore = exposeProperty(part, "sizexml")
      print(part.sizexml) -- Now accessible restore() -- Restore
      original state
]=]
declare function setscriptable(
   object: Object,
   property: string,
   scriptable: boolean
): boolean

--[=[
    - - Set the identity level
]=]
declare function getthreadidentity(): number


--[=[ scripts ]=]

--[=[
    return previousHash ~= nil and previousHash ~= currentHash end
]=]
declare function getscripthash(script: CoreScript | LocalScript | ModuleScript | Script): string?

--[=[
    return oldNamecall(self, ...) end))
]=]
declare function getcallingscript(): BaseScript | ModuleScript | nil

--[=[
    if thread then print(coroutine.status(thread))
      print(getscriptfromthread(thread) == runningScript) -- true
      else warn("No running script thread was available") end
]=]
declare function getscriptthread(script: LocalScript | ModuleScript | Script): thread?

--[=[
    listRunningScripts()
]=]
declare function getrunningscripts(): {LuaSourceContainer}

--[=[
    local mainScript = findScript("MainLocalScript") if mainScript
      then print("Found:", mainScript:GetFullName()) end
]=]
declare function getscripts(): {BaseScript | ModuleScript}

--[=[
    - - Get bytecode - - Get script environment
]=]
declare function getscriptclosure(script: LocalScript | ModuleScript | Script): Closure | string

--[=[
    lua -- Provide a name for better error messages local func =
      loadstring("error('test')", "MyScript") func() -- Error will
      reference "MyScript"
]=]
declare function loadstring(
   code: string,
   chunkname?: string
): Closure?, string?

--[=[
    -- Call a function from the script if env.SomeFunction then
      env.SomeFunction() end else warn("No running script
      environment was available") end
]=]
declare function getsenv(script: LocalScript | ModuleScript | Script): Loose?

--[=[
    - returns cached ModuleScripts, not only loaded ones - use
      getloadedmodules for only required modules
]=]
declare function getmodules(): {ModuleScript}

--[=[
    - - Retrieve script bytecode - - Hash script bytecode
]=]
declare function decompile(
   source: LuaSourceContainer | string,
   options: DecompilerOptions?
): string

--[=[
    -- Check what script a connection is from local connection
      connection =
      game:GetService("RunService").Heartbeat:Connect(function()
      local thread = coroutine.running() local scriptSource =
      getscriptfromthread(thread) if scriptSource then
      print("Heartbeat from:", scriptSource.Name) end
      connection:Disconnect() end)
]=]
declare function getscriptfromthread(thread: thread): BaseScript | ModuleScript | nil

--[=[
    - - Get a hash of the same bytecode - - Get the script's
      function
]=]
declare function getscriptbytecode(script: CoreScript | LocalScript | ModuleScript | Script): string

--[=[
    - C closures are rejected
]=]
declare function getfunctionbytecode(func: Closure): string

--[=[
    if gameThread then print(isexecutorthread(gameThread)) -- false
      end
]=]
declare function isexecutorthread(thread?: thread): boolean

--[=[
    lua for , module in ipairs(getloadedmodules()) do local env =
      getsenv(module) if env then print("Module:", module.Name) for
      key, value in pairs(env) do print(" ", key, type(value)) end
      end end
]=]
declare function getloadedmodules(): {ModuleScript}


--[=[ instances ]=]

--[=[
    - the result is a snapshot of the current cache - Nil-parented
      instances are included when they are cached - Later calls may
      contain additional entries
]=]
declare function getinstances(): Loose

--[=[
    -- This is the same table used by the cache library local folder
      = Instance.new("Folder") print(cache.iscached(folder)) -- true
      folder:Destroy()
]=]
declare function getinstancecache(): Loose

--[=[
    -- Supply the container whose ClickDetectors you intend to
      activate clickAll(workspace)
]=]
declare function fireclickdetector(
   detector: ClickDetector,
   distance?: number,
   event?: string) -> (
)

--[=[
    local frame = Instance.new("Frame") frame.Size = UDim2.new(0,
      200, 0, 100) frame.Position = UDim2.new(0.5, -100, 0.5, -50)
      frame.Parent = gui
]=]
declare function gethui(): BasePlayerGui

--[=[
    lua local function findInTable(tbl, target) for , item in
      ipairs(tbl) do if typeof(item) == "Instance" and
      compareinstances(item, target) then return true end end return
      false end
]=]
declare function compareinstances(
   a: Instance,
   b: Instance
): boolean

--[=[
    ## Auto-Activate All Prompts
]=]
declare function fireproximityprompt(prompt: ProximityPrompt) -> ()

--[=[
    for , part in ipairs(parent:GetChildren()) do if
      part:IsA("BasePart") then firetouchinterest(hrp, part, 0)
      task.wait() firetouchinterest(hrp, part, 1) end end end
]=]
declare function firetouchinterest(
   part: BasePart,
   target: BasePart,
   toggle: boolean | number) -> (
)

--[=[
    - Finding cached hidden instances: Locate instances that are no
      longer parented - Script discovery: Find scripts that were
      parented to nil - Cache inspection: See which cached instances
      currently have no parent
]=]
declare function getnilinstances(): Loose

--[=[
    for , entry in ipairs(connections) do print(entry.Name,
      entry.Priority, entry.Function, entry.Thread) end
]=]
declare function getrendersteppedlist(): Loose

--[=[
    lua -- Verify they're the same underlying instance
      print(compareinstances(folder, clone)) -- true
]=]
declare function cloneref(instance: Instance): Instance

--[=[
    lua -- Find RemoteFunction callbacks for , obj in
      ipairs(game:GetDescendants()) do if obj:IsA("RemoteFunction")
      then local callback = getcallbackvalue(obj, "OnClientInvoke")
      if callback then print("Found callback on:",
      obj:GetFullName()) end end end
]=]
declare function getcallbackmember(
   object: Object,
   property: string,
   returnRaw?: boolean
): any?

--[=[
    lua -- Find RemoteFunction callbacks for , obj in
      ipairs(game:GetDescendants()) do if obj:IsA("RemoteFunction")
      then local callback = getcallbackvalue(obj, "OnClientInvoke")
      if callback then print("Found callback on:",
      obj:GetFullName()) end end end
]=]
declare function getcallbackvalue(
   object: Object,
   property: string,
   returnRaw?: boolean
): any? -- alias


--[=[ signals ]=]

--[=[
    - Understanding signal argument structure - Building dynamic
      signal handlers - Debugging signal connections
]=]
declare function getsignalargumentsinfo(signal: RBXScriptSignal): Loose

--[=[
    for i, entry in ipairs(whitelist) do
      print(string.format("%s.%s", entry.Parent, entry.Event)) end
]=]
declare function getsignalwhitelist(): Loose

--[=[
    - Not all signals can be replicated - Incorrect argument counts
      or types throw an error - Server validation may still reject
      the action
]=]
declare function replicatesignal(
   signal: RBXScriptSignal,
   ...: any
)

--[=[
    | Property/Method | Type | Description | | - | - | - | | Enabled
      | boolean | Whether the connection is active | | ForeignState
      | boolean | Whether it's from a different Luau state | |
      LuaConnection | boolean | Whether it's a Luau connection | |
      LuaWaitConnection | boolean | Whether the connection
      represents a waiting thread | | Function | function? | the
      connected function, or nil for a foreign/C connection | |
      Thread | thread? | the connection's thread, or nil for a
      foreign/C connection | | Fire(...) | method | Fire this
      connection only | | Defer(...) | method | Deferred fire | |
      Disconnect() | method | Disconnect this connection | |
      Disable() | method | Temporarily disable | | Enable() | method
      | Re-enable after disable |
]=]
declare function getconnections(signal: RBXScriptSignal): {Connection}

--[=[
    if cansignalreplicate(signal) then replicatesignal(signal,
      game.Players.LocalPlayer, 0) else print("This signal cannot be
      replicated") end
]=]
declare function cansignalreplicate(signal: RBXScriptSignal): boolean

--[=[
    print("PlayerAdded expects:") for i, argType in ipairs(args) do
      print(i, argType) end
]=]
declare function getsignalarguments(signal: RBXScriptSignal): Loose

--[=[
    - All Luau handlers are called immediately - Arguments are
      passed to each handler - use getconnections to fire specific
      connections only
]=]
declare function firesignal(
   signal: RBXScriptSignal,
   ...: any
)


--[=[ console ]=]

--[=[
    - use rconsoleshow or rconsoletoggle to reveal it again
]=]
declare function rconsolehide()

--[=[
    - Call rconsoletop(false) to restore normal window ordering
]=]
declare function rconsoletop(shouldBeTop: boolean) -> ()

--[=[
    if rconsolehidden() then print("Console is now hidden") end
]=]
declare function rconsolehidden(): boolean

--[=[
    - Only one console window can exist at a time - the console
      persists until rconsolehide is called or the game closes - use
      \n for newlines in console output
]=]
declare function rconsoleshow()

--[=[
    rconsoleprint("Fresh start!\n")
]=]
declare function rconsoleclear()

--[=[
    - A newline is appended automatically - Tokens such as @@RED@@
      change the console color instead of printing text
]=]
declare function rconsoleprint(
   data: any,
   async?: boolean,
   escape?: boolean) -> (
)

--[=[
    rconsoleerr("Failed to load module!") rconsoleerr("Connection
      timed out")
]=]
declare function rconsoleerr(
   data: any,
   async?: boolean) -> (
)

--[=[
    - This function yields until the user presses Enter - returns an
      empty string if the console is closed
]=]
declare function rconsoleinput(): string

--[=[
    rconsoleprint("Console is ready!\n")
]=]
declare function rconsolename(title: string) -> ()

--[=[
    rconsolewarn("Config file not found, using defaults")
      rconsolewarn("Low memory detected")
]=]
declare function rconsolewarn(
   data: any,
   async?: boolean) -> (
)

--[=[
    -- Toggle it back on rconsoletoggle() rconsoleprint("Console is
      visible again\n")
]=]
declare function rconsoletoggle()

--[=[
    rconsoleinfo("Script loaded successfully") rconsoleinfo("Found 5
      players in game")
]=]
declare function rconsoleinfo(
   data: any,
   async?: boolean) -> (
)


--[=[ filesystem ]=]

--[=[
    local allFiles = listAllFiles("mydata")
]=]
declare function listfiles(path: string): Loose

--[=[
    `delfolder` permanently deletes a folder and all of its
      contents, including files and subfolders
]=]
declare function delfolder(path: string) -> ()

--[=[
    return loadfile(path) end
]=]
declare function loadfile(path: string): Closure?, string?

--[=[
    if ensureFolder("logs") then print("Created logs folder") end
]=]
declare function makefolder(path: string) -> ()

--[=[
    lua local function safeRead(path) local success, result =
      pcall(readfile, path) if success then return result else
      warn("Failed to read:", result) return nil end end
]=]
declare function readfile(path: string): string

--[=[
    if safeDelete("myfile.txt") then print("File deleted") else
      print("File didn't exist") end
]=]
declare function delfile(path: string) -> ()

--[=[
    -- use it in a GUI local imageLabel = Instance.new("ImageLabel")
      imageLabel.Size = UDim2.fromOffset(256, 256) imageLabel.Image
      = imageUrl imageLabel.Parent = gethui()
]=]
declare function getcustomasset(path: string): string

--[=[
    - This is a yielding function - File must contain valid Luau
      code - Return values from the file are discarded; use loadfile
      when they are needed - Errors in the file will propagate
]=]
declare function dofile(path: string) -> ()

--[=[
    ensureFolder("data") ensureFolder("data/saves")
      writefile("data/saves/save1.json", "{}")
]=]
declare function isfolder(path: string): boolean

--[=[
    local content = safeRead("config.json") if content then
      print("Config loaded") else print("Config not found") end
]=]
declare function isfile(path: string): boolean

--[=[
    lua -- Write binary data (as string) local binary =
      string.char(0, 1, 2, 3, 255) writefile("binary.bin", binary)
]=]
declare function writefile(
   path: string,
   data: string) -> (
)

--[=[
    log("Script started") log("Player joined") log("Event
      triggered")
]=]
declare function appendfile(
   path: string,
   data: string) -> (
)


--[=[ input ]=]

--[=[
    -- Click space multiple times for i = 1, 5 do keyclick(0x20)
      task.wait(0.1) end
]=]
declare function keyclick(keycode: number) -> ()

--[=[
    - use Windows virtual-key codes - Always release keys that you
      press - Check iswindowactive() before simulating input
]=]
declare function keypress(keycode: number) -> ()

--[=[
    -- Three wheel steps up mousescroll(120 3)
]=]
declare function mousescroll(delta: number) -> ()

--[=[
    lua -- Right click to open context menu mouse2click()
]=]
declare function mouse2click()

--[=[
    lua -- Hold shift for 1 second keypress(0x10) -- Shift
      task.wait(1) keyrelease(0x10)
]=]
declare function keyrelease(keycode: number) -> ()

--[=[
    lua -- Wait until game is focused before executing repeat
      task.wait() until iswindowactive() print("Game is now
      focused!")
]=]
declare function iswindowactive(): boolean

--[=[
    lua mouse2press() task.wait(0.5) mouse2release()
]=]
declare function mouse2release()

--[=[
    -- Move to specific button location mousemoveabs(500, 300)
      mouse1click()
]=]
declare function mousemoveabs(
   x: number,
   y: number) -> (
)

--[=[
    lua mouse1press() task.wait(0.5) mouse1release()
]=]
declare function mouse1release()

--[=[
    lua mouse2press() task.wait(0.5) mouse2release()
]=]
declare function mouse2press()

--[=[
    -- Double click mouse1click() task.wait(0.05) mouse1click()
]=]
declare function mouse1click()

--[=[
    lua -- Draw a circle with mouse movement for i = 0, 360, 5 do
      local rad = math.rad(i) local dx = math.cos(rad) 2 local dy =
      math.sin(rad) 2 mousemoverel(dx, dy) task.wait(0.01) end
]=]
declare function mousemoverel(
   dx: number,
   dy: number) -> (
)

--[=[
    lua -- Simulate dragging mouse1press() for i = 1, 100 do
      mousemoverel(5, 0) task.wait(0.01) end mouse1release()
]=]
declare function mouse1press()


--[=[ Encoding ]=]

--[=[
    ## Example
]=]
declare function zstdcompress(
   data: string,
   level: number?
): string

--[=[
    - - Decode from Base64
]=]
declare function base64encode(data: string): string

--[=[
    ## Example
]=]
declare function zstddecompress(data: string): string

--[=[
    if size is too small, decompression fails. When persisting
      compressed data, store the original byte length alongside it
]=]
declare function lz4decompress(
   data: string,
   size: number
): string

--[=[
    - - Encode to Base64
]=]
declare function base64decode(data: string): string

--[=[
    -- Lower compression (random data) local random = "" for i = 1,
      1000 do random = random .. string.char(math.random(0, 255))
      end local comp2 = lz4compress(random) print(#comp2 / #random)
      -- Closer to 1
]=]
declare function lz4compress(data: string): string


--[=[ miscellaneous ]=]

--[=[
    -- Warning message messagebox("Something went wrong!",
      "Warning", 0 + 48)
]=]
declare function messagebox(
   text: string,
   caption: string,
   flags: number
): number

--[=[
    saveinstance({workspace.Terrain, workspace.CurrentCamera},
      options)
]=]
declare function saveinstance(
   root: Instance | { Instance },
   options: SaveInstanceOptions?) -> (
)

--[=[
    - Flag names are case-sensitive - Values are always strings -
      Some flags require restart to take effect - Not all flags can
      be modified
]=]
declare function setfflag(
   name: string,
   value: string) -> (
)

--[=[
    - the value must be non-negative - Higher FPS may increase
      CPU/GPU usage
]=]
declare function setfpscap(fps: number) -> ()

--[=[
    - Tables are not automatically JSON-encoded; encode structured
      data explicitly when needed
]=]
declare function setclipboard(data: any) -> ()

--[=[
    -- Check if a feature is enabled local enabled =
      getfflag("FFlagSomeFeature") print("Feature enabled:", enabled
      == "true")
]=]
declare function getfflag(name: string): string

--[=[
    if currentCap == 0 then setfpscap(60) else setfpscap(0) end
]=]
declare function getfpscap(): number

--[=[
    if success and response.Success then print("Got data:",
      response.Body) elseif success then warn("HTTP Error:",
      response.StatusCode, response.StatusMessage) else
      warn("Request failed:", response) end
]=]
declare function request(options: Loose): Loose

--[=[
    lua local name, version = identifyexecutor() print("Name:",
      name) print("Version:", version)
]=]
declare function identifyexecutor(): string, string

--[=[
    lua saveplace()
]=]
declare function saveplace(options: SaveInstanceOptions?) -> ()

--[=[
    -- Now nothing will run after teleporting
]=]
declare function clearqueueonteleport()

--[=[
    - use clearqueueonteleport to clear the queue - Every queued
      script is removed by clearqueueonteleport
]=]
declare function queueonteleport(script: string) -> ()

--[=[
    - Do not parse the identifier or assume a particular format -
      Avoid logging or transmitting it unless the user expects that
      behavior
]=]
declare function gethwid(): string

--[=[
    - This is distinct from the operating-system clipboard used by
      setclipboard - Non-string values use the same tostring
      conversion as setclipboard
]=]
declare function setrbxclipboard(value: any) -> ()

--[=[
    lua local processId = getprocessidentifier() print("Game process
      ID:", processId) print(processId > 0) -- true
]=]
declare function get_process_identifier(): number


--[=[ drawing ]=]

--[=[
    local circle = Drawing.new("Circle") updateDrawing(circle, {
      Position = Vector2.new(400, 300), Radius = 50, Color =
      Color3.fromRGB(0, 255, 0), Filled = true, Visible = true })
]=]
declare function setrenderproperty(
   drawing: Drawing,
   property: string,
   value: any) -> (
)

--[=[
    print(pos) -- 500, 500 print(radius) -- 100 print(color) -- 1,
      0, 0
]=]
declare function getrenderproperty(
   drawing: Drawing,
   property: string
): any

--[=[
    lua local function safeRemove(obj) if isrenderobj(obj) then
      obj:Remove() return true end return false end
]=]
declare function isrenderobj(value: any): boolean

--[=[
    - Script cleanup: Remove all drawings when a script ends -
      Reset: Clear all visuals before recreating them - Cleanup:
      Stop every active drawing from rendering
]=]
declare function cleardrawcache()


--[=[ table APIs ]=]

declare bit: {
      badd: (...: any): number,
      bsub: (...: any): number,
      bmul: (...: any): number,
      bdiv: (...: any): number,
      band: (...: any): number,
      bor: (...: any): number,
      bxor: (...: any): number,
      bnot: (value: number): number,
      bswap: (value: number): number,
      ror: (
         value: number,
         count: number
      ): number,
      rol: (
         value: number,
         count: number
      ): number,
      lshift: (
         value: number,
         count: number
      ): number,
      rshift: (
         value: number,
         count: number
      ): number,
      arshift: (
         value: number,
         count: number
      ): number,
      tohex: (value: number): string,
      tobit: (value: number): number,
}

declare cache: {
      replace: (
         instance: Instance,
         replacement: Instance) -> (
      ),
      invalidate: (instance: Instance) -> (),
      iscached: (instance: Instance): boolean,
}

declare crypt: {
      generatekey: (): string,
      generatebytes: (length: number): string,
      hash: (
         data: string,
         algorithm: string,
         key?: string
      ): string,
      hmac: (
         key: string,
         data: string,
         algorithm: string
      ): string,
      encrypt: (
         data: string,
         key: string,
         iv?: string,
         mode?: string
      ): string, string,
      random: (length: number): string,
      decrypt: (
         data: string,
         key: string,
         iv: string,
         mode?: string
      ): string,
}

declare debug: {
      getupvalue: (
         func: Closure | number,
         index: number
      ): any,
      setinfo: (
         func_or_level: Closure | number | ProtoProxy,
         info: Loose) -> (
      ),
      getproto: (
         func: Closure | number | ProtoProxy,
         index: number,
         activated?: boolean
      ): ProtoProxy | {Closure},
      getprotos: (func: Closure | number | ProtoProxy): {ProtoProxy},
      setupvalue: (
         func: Closure | number,
         index: number,
         value: any) -> (
      ),
      getupvalues: (func: Closure | number): Loose,
      getstack: (
         level: number,
         index?: number
      ): any | {any},
      getstack: (
         thread: thread,
         level: number,
         index?: number
      ): any | {any},
      getinfo: (func_or_level: Closure | number | ProtoProxy): Loose,
      setconstant: (
         func: Closure | number | ProtoProxy,
         index: number,
         value: any
      ): Closure,
      getcallstack: (thread?: thread): {{func: Closure, currentline: number?}},
      setstack: (
         level: number,
         index: number,
         value: any) -> (
      ),
      setstack: (
         thread: thread,
         level: number,
         index: number,
         value: any) -> (
      ),
      getconstant: (
         func: Closure | number | ProtoProxy,
         index: number
      ): any,
      validlevel: (
         level: number,
         thread?: thread
      ): boolean,
      getconstants: (func: Closure | number | ProtoProxy): Loose,
}

declare DecompilerFormatter: {
      new: (): DecompilerFormatter,
}

declare DecompilerOptions: {
      new: (): DecompilerOptions,
}

declare DrawFont: {
      Register: (
         data: string,
         options: DrawFontOptions
      ): DrawFont?,
}

declare Drawing: {
      new: (type: "Line" | "Circle" | "Square" | "Triangle" | "Text" | "Image" | "Quad"): DrawingObject,
}

declare DrawingImmediate: {
      GetPaint: (zIndex: number?): VoltSignal,
}

declare LuaStateProxy: {
      new: (): LuaStateProxy?,
}

declare net: {
      is_available: (): boolean,
}

declare oth: {
      get_root_callback: (): Closure?,
      unhook: (target: Closure): boolean,
      hook: (
         target: Closure,
         hook: Closure
      ): Closure,
      get_original_thread: (): thread?,
      is_hook_thread: (): boolean,
}

declare SaveInstanceOptions: {
      new: (): SaveInstanceOptions,
}

declare VoltSignal: {
      new: (): VoltSignal,
}

declare WebSocket: {
      connect: (url: string): WebSocket,
      OnClose:Connect: (callback: () -> ()): VoltConnection,
      OnMessage:Connect: (callback: (message: string, isBinary: boolean) -> ()): VoltConnection,
}

type font = {
      GetTextBounds: (
         size: number,
         text: string
      ): Vector2,
}

type func = {
      : (...: any): ...any,,
      : (...: any): ...any,,
}

type state = {
      Execute: (
         source: string,
         ...: any
      ),
      GetActors: (): {Actor},
}

type VoltConnection = {
      Disconnect: (),
}

type VoltSignal = {
      Fire: (...: any),
      Once: (f: Closure): VoltConnection,
      Wait: (): any,
      Connect: (f: Closure): VoltConnection,
}

type WebSocket = {
      Send: (
         message: string,
         isBinary?: boolean) -> (
      ),
      Close: (),
}
