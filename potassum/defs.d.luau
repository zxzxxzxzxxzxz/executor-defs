--[=[
    a function value crossing the executor boundary in either direction
    @note: arguments and returns stay unchecked so a call with the wrong arity
      still typechecks
]=]
type Closure = ( ...any ) -> ...any

--[=[
    the escape hatch for a table whose keys this file does not model, a returned
    metatable or a regex match record both land here
    @note: any string key reads back as any so a misspelled name never errors
]=]
type Loose = { [ string ]: any }

--[=[
    the class names that pick a closed property list out of the shapes below
    @note: the union is exact so a name outside it finds no overload
]=]
type DrawClass = 'Line' | 'Text' | 'Image' | 'Circle' | 'Square' |
    'Triangle' | 'Quad' | 'Font' | 'Shader';

--[=[
    every drawn object carries the base members, the per class shapes below add
    their own on top so a literal class name resolves to a real property list
    @note: the shapes stay closed on purpose, a typo in a property should error
      rather than disappear into an index signature
]=]
type DrawingBase = {
        Visible: boolean,
        ZIndex: number,
        Transparency: number,
        Color: Color3,
        Destroy: ( self: DrawingBase ) -> (),
        Remove: ( self: DrawingBase ) -> (),
}

type DrawingLine = DrawingBase & {
        From: Vector2,
        To: Vector2,
        Thickness: number,
}

type DrawingText = DrawingBase & {
        Text: string,
        --[=[
            the point size of the string where the other classes use Size for an
            extent
        ]=]
        Size: number,
        Center: boolean,
        Outline: boolean,
        OutlineColor: Color3,
        Position: Vector2,
        --[=[
            one of the numbers under Drawing.Font.Fonts rather than a Font value
        ]=]
        Font: number,
        --[=[
            the measured extent of the laid out string
            @note: read only, writing it does not resize anything
        ]=]
        TextBounds: Vector2,
}

type DrawingImage = DrawingBase & {
        --[=[
            the encoded image carried as a string rather than an asset id
        ]=]
        Data: string,
        Size: Vector2,
        Position: Vector2,
        Rounding: number,
}

type DrawingCircle = DrawingBase & {
        Position: Vector2,
        Radius: number,
        Thickness: number,
        Filled: boolean,
        --[=[
            how many straight segments stand in for the outline
        ]=]
        NumSides: number,
}

type DrawingSquare = DrawingBase & {
        Position: Vector2,
        Size: Vector2,
        Thickness: number,
        Filled: boolean,
}

type DrawingTriangle = DrawingBase & {
        PointA: Vector2,
        PointB: Vector2,
        PointC: Vector2,
        Thickness: number,
        Filled: boolean,
}

type DrawingQuad = DrawingBase & {
        PointA: Vector2,
        PointB: Vector2,
        PointC: Vector2,
        PointD: Vector2,
        Thickness: number,
        Filled: boolean,
}

--[=[
    the shape behind the Font class, a handle whose only extra member
    is the face it was built from
]=]
type DrawingFont = DrawingBase & {
        --[=[
            the face data as a string, the same field the image class uses for a
            bitmap
        ]=]
        Data: string,
}

--[=[
    Shader is the one shape with methods of its own
    @note: Create must run again after every edit to Vertex or Pixel, and
      Set and Get only work once the shader is compiled because the constant
      buffer layout is unknown until then
]=]
type DrawingShader = DrawingBase & {
        Vertex: string,
        Pixel: string,
        Position: Vector2,
        Size: Vector2,
        Create: ( self: DrawingShader ) -> (),
        --[=[
            writes one constant into the compiled shader
            @param name the constant exactly as the stage source declares it
        ]=]
        Set: (
            self: DrawingShader,
            name: string,
            value: number | boolean | Vector2 | Color3 | { number }
        ) -> (),
        Get: (
            self: DrawingShader,
            name: string
        ) -> number | boolean | Vector2 | Color3 | { number },
}

--[=[
    the open shape stays available for handles built from a class name that
    is not known until runtime
]=]
type DrawingObject = {
        Visible: boolean,
        ZIndex: number,
        Transparency: number,
        Color: Color3,
        Destroy: ( self: DrawingObject ) -> (),
        Remove: ( self: DrawingObject ) -> (),
        --[=[
            any name the members above do not declare reads through here
            @note: a typo in a property stops erroring in the editor here
              and reads back as any
        ]=]
        [ string ]: any,
}

--[=[
    the options table that request and http request accept
    @note: Url and Method are the only required fields, a table literal missing
      the rest still typechecks
]=]
type HttpRequest = {
        Url: string,
        Method: string,
        Body: string?,
        --[=[
            a Loose map keyed by header name with the value type left open
        ]=]
        Headers: Loose?,
        --[=[
            optional, leaving it out means no cookies go with the request
        ]=]
        Cookies: Loose?,
}

--[=[
    what request hands back once the call comes home
    @note: a transport failure throws instead of arriving here as a failed
      response
]=]
type HttpResponse = {
        Body: string,
        StatusCode: number,
        StatusMessage: string,
        --[=[
            reports that the call finished rather than what the server answered
            @note: StatusCode is the field carrying the status itself
        ]=]
        Success: boolean,
        Headers: Loose,
}

--[=[
    the options table saveinstance takes where every field is optional
    @note: a field left out keeps the saver default rather than a zero value
]=]
type SaveInstanceOptions = {
        FileName: string?,
        --[=[
            writes script source where the dump would otherwise carry bytecode
        ]=]
        Decompile: boolean?,
        NilInstances: boolean?,
        RemovePlayerCharacters: boolean?,
        SavePlayers: boolean?,
        --[=[
            the bound the decompile pass works to, read only when
            Decompile is set
        ]=]
        DecompileTimeout: number?,
        MaxThreads: number?,
        --[=[
            a flat list of names whose scripts skip the decompile pass
        ]=]
        DecompileIgnore: { string }?,
        ShowStatus: boolean?,
        IgnoreDefaultProps: boolean?,
        IsolateStarterPlayer: boolean?,
}

--[=[
    the connection record getconnections and getconnection return for a signal
    @note: Disconnect takes the connection out of the signal while Disable only
      silences it and leaves it in place
]=]
type SignalConnection = {
        Enabled: boolean,
        ForeignState: boolean,
        LuaConnection: boolean,
        --[=[
            optional, the handler behind the connection and nil when there
            is no Lua one to reach
        ]=]
        Function: Closure?,
        Thread: thread?,
        Script: LuaSourceContainer?,
        Fire: (
            self: SignalConnection,
            ...any
        ) -> (),
        Defer: (
            self: SignalConnection,
            ...any
        ) -> (),
        Disconnect: ( self: SignalConnection ) -> (),
        Disable: ( self: SignalConnection ) -> (),
        Enable: ( self: SignalConnection ) -> (),
}

--[=[
    one entry from getsignalwhitelist naming a signal this client may fire
]=]
type SignalWhitelistInfo = {
        --[=[
            the instance holding the signal carried as a string not an Instance
        ]=]
        Parent: string,
        Event: string,
}

--[=[
    the handle that Connect and Once hand back for one PsmSignal subscription
    @note: Disconnect is the only member and nothing else drops the connection
]=]
type PsmConnection = {
        Disconnect: ( self: PsmConnection ) -> (),
}

--[=[
    the signal object the psm helpers build and the render and socket events
    hand back
    @note: a connection lives until Disconnect runs, letting the handle go
      does not close it
]=]
type PsmSignal = {
        Connect: (
            self: PsmSignal,
            callback: Closure
        ) -> PsmConnection,
        Once: (
            self: PsmSignal,
            callback: Closure
        ) -> PsmConnection,
        --[=[
            stops the calling thread until the signal fires
            @return the fired values, the count is not narrowed
        ]=]
        Wait: ( self: PsmSignal ) -> ...any,
        Fire: (
            self: PsmSignal,
            ...any
        ) -> (),
}

--[=[
    the packet handed to a raknet receive or send hook
    @note: Priority, Reliability and OrderingChannel are raw numbers rather than
      Enum values, the As fields read one payload in three forms
]=]
type RakNetPacket = {
        PacketId: number,
        Size: number,
        Priority: number,
        Reliability: number,
        OrderingChannel: number,
        AsBuffer: buffer,
        AsString: string,
        AsArray: { any },
        --[=[
            replaces the payload the hook passes on to the transport
        ]=]
        SetData: (
            self: RakNetPacket,
            data: buffer | string | { number }
        ) -> (),
        --[=[
            keeps this packet from going through and only means anything
            while a hook holds it
        ]=]
        Block: ( self: RakNetPacket ) -> (),
}

--[=[
    a pattern built by Regex new and reused across calls
]=]
type RegexHandle = {
        Match: (
            self: RegexHandle,
            contents: string
        ) -> Loose,
        --[=[
            every hit in contents as a loose record, the capture keys are
            unmodelled so each read comes back as any
        ]=]
        MatchMany: (
            self: RegexHandle,
            contents: string
        ) -> Loose,
        Replace: (
            self: RegexHandle,
            contents: string,
            replacement: string
        ) -> string,
}

--[=[
    one socket from WebSocket connect or new
    @note: the payload a handler receives is unmodelled because PsmSignal hands
      back varargs
]=]
type WebSocket = {
        --[=[
            the frame goes out as text, a binary payload has no route here
        ]=]
        Send: (
            self: WebSocket,
            message: string
        ) -> (),
        Close: ( self: WebSocket ) -> (),
        OnMessage: PsmSignal,
        OnClose: PsmSignal,
}

--[=[
    the stand-in the proto helpers return for a prototype still held outside Lua
    @note: CodeHash is the only member and it identifies the prototype
]=]
type ProtoProxy = {
        CodeHash: number,
}

--[=[
    the accepted spellings of a function target across the debug members
    @note: a number and a ProtoProxy are handles rather than callable values so
      they go where a debug member asks for a target
]=]
type DebugTarget = Closure | number | ProtoProxy

--[=[ actor ]=]


--[=[
    hands back a fresh bindable event and the id a remote actor passes to
    get_comm_channel to reach that same event
    @return the lookup id first then the event to fire on it
]=]
declare function create_comm_channel( ): ( number, BindableEvent )
--[=[
    resolves an id that arrived from another actor back to its event
    @param id the number create_comm_channel handed to the sending side
]=]
declare function get_comm_channel(
    id: number
): BindableEvent
--[=[
    the actors that exist at the moment of the call as a plain array that does
    not update itself afterwards
]=]
declare function getactors( ): { Actor }
--[=[
    the worker threads that belong to actors and the only way to get a thread
    value for the debug and thread helpers
]=]
declare function getactorthreads( ): { thread }
--[=[
    the destroyed actors the runtime still holds so a leak hunt has a list to
    walk after things are torn down
]=]
declare function getdeletedactors( ): { thread }
--[=[
    reports whether the calling thread is one of the parallel actor workers
    @return true while this thread runs off the main one
]=]
declare function is_parallel( ): boolean
--[=[
    compiles a string and runs it on another actor
    @param actor the actor that carries out the work
    @param source chunk text compiled at the call rather than a ready closure
    @param ... values the chunk receives as its own arguments
]=]
declare function run_on_actor(
    actor: Actor,
    source: string,
    ...: any
): ()
--[=[
    compiles a string and resumes one thread that is already stopped
    @param thread the coroutine to resume rather than a freshly started one
    @param source chunk text compiled at the call rather than a ready closure
    @param ... values the chunk receives as its own arguments
]=]
declare function run_on_thread(
    thread: thread,
    source: string,
    ...: any
): ()

--[=[
    the underscore spelling of getactors with no behavior of its own
    @return what getactors returns at that same moment
]=]
declare function get_actors( ): { Actor }
--[=[
    the underscore spelling of getactorthreads with no behavior of its own
    @return what getactorthreads returns at that same moment
]=]
declare function get_actor_threads( ): { thread }
--[=[
    the underscore spelling of getdeletedactors with no behavior of its own
    @return what getdeletedactors returns at that same moment
]=]
declare function get_deleted_actors( ): { thread }

--[=[ cache ]=]


declare cache: {
        --[=[
            throws the stored entry away so a later read walks the object again
            this is the fix for a value that changed behind the cached copy
        ]=]
        invalidate: ( instance: Instance ) -> (),
        --[=[
            tells whether something is already stored for an instance
            @return true when a read answers from the cached copy
        ]=]
        iscached: ( instance: Instance ) -> boolean,
        --[=[
            moves the entry held for one object over onto another
            @param target the instance the cache knows right now
            @param replacement the instance that takes its place
        ]=]
        replace: (
            target: Instance,
            replacement: Instance
        ) -> (),
}

--[=[
    a second reference to the same object without going through the global name
    the clone keeps the reference out of the caller environment so a hook on the
    original name does not capture this handle
]=]
declare function cloneref(
    instance: Instance
): Instance
--[=[
    the longer spelling of cloneref with no behavior of its own
    @return the same clone cloneref hands back for that instance
]=]
declare function clonereference(
    instance: Instance
): Instance
--[=[
    comparison of two instances that does not lean on the two handles matching
    @return true when both arguments denote the same object
]=]
declare function compareinstances(
    left: Instance,
    right: Instance
): boolean

--[=[ closure ]=]


--[=[
    true when the current thread came from the engine rather than the executor
    it is the usual guard at the top of a hook that has to stay invisible
]=]
declare function checkcaller( ): boolean
--[=[
    a second closure over the same code so a hook on one leaves the other
    alone and keeps a working handle before a global gets replaced
]=]
declare function clonefunction(
    func: Closure
): Closure
--[=[
    an opaque string the executor derives from a function object
    @return a label to compare rather than a value to decode or store
]=]
declare function getfunctionhash(
    func: Closure
): string
--[=[
    swaps the body of target for hook and hands back what was there before
    @param hook the replacement that takes the arguments meant for target
    @return the original closure so the real implementation stays reachable
]=]
declare function hookfunction(
    target: Closure,
    hook: Closure
): Closure
--[=[
    true when the function is one of the callbacks the engine exposes instead
    of code compiled from source
]=]
declare function iscclosure(
    func: Closure
): boolean
--[=[
    true when the function was made by the executor and not something the
    game already carried
]=]
declare function isexecutorclosure(
    func: Closure
): boolean
--[=[
    tells whether a replacement is sitting on that function so a second swap
    does not go in unnoticed
]=]
declare function isfunctionhooked(
    target: Closure
): boolean
--[=[
    true for a function built from source where iscclosure reports an engine
    callback instead
]=]
declare function islclosure(
    func: Closure
): boolean
--[=[
    true when the function is the value a closure wrapper handed back rather
    than the object that went in
]=]
declare function isnewcclosure(
    func: Closure
): boolean
--[=[
    true when the given thread belongs to injected code where checkcaller
    only answers for the one that is running
]=]
declare function isourthread(
    thread: thread
): boolean
--[=[
    wraps func so a call out of it is reported as an engine callback rather
    than as injected source and it belongs on a hook body that other code
    gets to inspect
    @param name optional name the returned closure is reported under
    @return a fresh function while the argument keeps its own body
]=]
declare function newcclosure(
    func: Closure,
    name: string?
): Closure
--[=[
    wraps func the way newcclosure does and reports the result as compiled
    source instead of an engine callback
    @param name optional name the returned closure is reported under
]=]
declare function newlclosure(
    func: Closure,
    name: string?
): Closure
--[=[
    takes the replacement off target and puts the implementation that was
    there before back in place
]=]
declare function restorefunction(
    target: Closure
): Closure
--[=[
    keeps a function off the recorded call stack so a fault raised inside it
    does not show the layer that installed it
    @param func the closure to hide or a number used in its place
    @param hidden false to have it show on the stack again
]=]
declare function setstackhidden(
    func: Closure | number,
    hidden: boolean
): ()
--[=[
    the environment of the returned chunk is the global environment so a loaded
    string sees the same injected globals as the script that loaded it
    @param chunkname optional label the chunk carries into runtime errors
    @return the chunk on success otherwise nil then the compile error
]=]
declare function loadstring(
    source: string,
    chunkname: string?
): ( Closure?, string? )

--[=[ console ]=]


--[=[
    brings up the on screen developer console
    rconsoleopen is absent from the docs but present in the builds
    @return whether the console is up after the call
]=]
declare function rconsoleopen( ): boolean
--[=[
    takes the console window off the screen
    rconsoleopen brings it up again
]=]
declare function rconsoleclose( ): ()
--[=[
    empties every line already printed to the console
    the window itself stays open
]=]
declare function rconsoleclear( ): ()
--[=[
    builds the developer console window
    rconsoledestroy tears it down again
]=]
declare function rconsolecreate( ): ()
--[=[
    tears the developer console window down
    rconsolecreate builds it again
]=]
declare function rconsoledestroy( ): ()
--[=[
    writes plain text to the console window
    rconsoleinfo rconsolewarn and rconsoleerror tag the level
]=]
declare function rconsoleprint(
    text: string
): ()
--[=[
    writes text to the console tagged at the info level
]=]
declare function rconsoleinfo(
    text: string
): ()
--[=[
    writes text to the console tagged at the warning level
]=]
declare function rconsolewarn(
    text: string
): ()
--[=[
    writes text to the console tagged at the error level
]=]
declare function rconsoleerror(
    text: string
): ()
--[=[
    reads the next line typed into the console window
    it waits until that text arrives
]=]
declare function rconsoleinput( ): string
--[=[
    sets the title bar text of the console window
    it takes the same title argument as rconsolename
]=]
declare function rconsolesettitle(
    title: string
): ()
--[=[
    sets a label on the console window from a title string
    it shares that argument with rconsolesettitle
]=]
declare function rconsolename(
    title: string
): ()

--[=[ crypt ]=]


--[=[
    holds the encoding hashing compression and cipher string helpers
    the table name is narrower than what its members cover
]=]
declare crypt: {
        --[=[
            turns base64 text back into the original string
            the result can hold raw bytes rather than readable text
        ]=]
        base64decode: ( data: string ) -> string,
        --[=[
            turns a raw string into base64 text
        ]=]
        base64encode: ( data: string ) -> string,
        --[=[
            decrypts cipher text back to the original string
            @param iv the vector handed back by encrypt
            @param mode cipher mode or leave it out for the default
        ]=]
        decrypt: (
            data: string,
            key: string,
            iv: string,
            mode: string?
        ) -> string,
        --[=[
            encrypts data and returns the cipher text together with its iv
            @param iv supply a vector or leave it out to get one returned
            @param mode cipher mode or leave it out for the default
            @return the cipher text then the iv that decrypt needs back
        ]=]
        encrypt: (
            data: string,
            key: string,
            iv: string?,
            mode: string?
        ) -> ( string, string ),
        --[=[
            makes a random byte string of the given length
        ]=]
        generatebytes: ( amount: number ) -> string,
        --[=[
            makes a key as a random byte string
            @param keyLength optional length or leave it out for the default
        ]=]
        generatekey: ( keyLength: number? ) -> string,
        --[=[
            hashes data and returns the digest as a string
            @param data the bytes to hash
            @param algorithm the digest named as a string
        ]=]
        hash: (
            data: string,
            algorithm: string
        ) -> string,
        --[=[
            keyed hash of data for verifying a message is intact
            @param algorithm the digest named as a string
        ]=]
        hmac: (
            key: string,
            data: string,
            algorithm: string
        ) -> string,
        --[=[
            compresses data with lz4
        ]=]
        lz4compress: ( data: string ) -> string,
        --[=[
            expands lz4 data back to the original string
            that original length is what compress has to keep
            @param originalLength the length before compressing
        ]=]
        lz4decompress: (
            data: string,
            originalLength: number
        ) -> string,
        --[=[
            returns a random string of the given length
        ]=]
        random: ( amount: number ) -> string,
}

--[=[ debug ]=]


--[=[
    the executor ships its own debug table, so this declaration repeats the
    roblox members too: redeclaring a global table in a definitions file
    replaces it whole for every script in the workspace
]=]
declare debug: {
        --[=[
            debug.info over a thread and level, over a bare level, or over a
            closure, the query string is a letter per field, so the result is
            positional and follows that string rather than a fixed record
        ]=]
        info: (
            <R...>( thread, number, string ) -> R...
        ) & (
            <R...>( number, string ) -> R...
        ) & (
            <A..., R1..., R2...>( ( A... ) -> R1..., string ) -> R2...
        ),
        --[=[
            the call stack rendered into one string for the current thread or
            for a thread given outright, a level drops the innermost frames and
            a message is the text the string opens with
        ]=]
        traceback: (
            ( string?, number? ) -> string
        ) & ( ( thread, string?, number? ) -> string ),
        --[=[
            opens a range in the profiler under this label
            @param label the name the range is listed under afterwards
        ]=]
        profilebegin: ( label: string ) -> (),
        --[=[
            closes the range that profilebegin left open
        ]=]
        profileend: () -> (),
        --[=[
            the tag that allocations are grouped under right now
        ]=]
        getmemorycategory: () -> string,
        --[=[
            groups the allocations made from here on under one tag
            @param tag the label the memory side of the profile shows
        ]=]
        setmemorycategory: ( tag: string ) -> (),
        --[=[
            puts allocations back on the category the engine picked
        ]=]
        resetmemorycategory: () -> (),

        --[=[
            a loose record for each frame of the current call stack
            @param offset how many of the innermost frames to leave out
        ]=]
        getcallstack: ( offset: number? ) -> { Loose },
        --[=[
            one entry out of the constant table of a function
            @param target the closure or call level or proto proxy to read
            @param index the position in the constant list, counting from 1
        ]=]
        getconstant: (
            target: DebugTarget,
            index: number
        ) -> any,
        --[=[
            the whole constant table of a function as one array
            @param target the closure or call level or proto proxy to read
        ]=]
        getconstants: ( target: DebugTarget ) -> { any },
        --[=[
            a loose record holding only the fields asked for, so which keys
            exist depends on the what string and never on the target shape
            @param target the closure or call level or proto proxy to read
            @param what letters that pick fields, absent gives the default set
        ]=]
        getinfo: (
            target: DebugTarget,
            what: string?
        ) -> Loose,
        --[=[
            the nested function body sitting at one index inside the target
            @param index the position in the proto list, counting from 1
            @param active chooses the proxy shape over the closures made from it
        ]=]
        getproto: (
            target: DebugTarget,
            index: number,
            active: boolean?
        ) -> ProtoProxy | { Closure },
        --[=[
            every nested function body inside the target
            @param target the closure or call level or proto proxy to walk
        ]=]
        getprotos: ( target: DebugTarget ) -> { ProtoProxy },
        --[=[
            the registry the engine keeps values in on behalf of native code
            @return a table keyed by whatever was stored there
        ]=]
        getregistry: ( ) -> { [ any ]: any },
        --[=[
            the mark that keeps an object out of stack traces, as stored on it
            @param object the closure or thread or loose table, optional
        ]=]
        getsafeenv: ( object: Closure | Loose | thread? ) -> boolean,
        --[=[
            reads back the mark that setuntouched writes
            @param object the closure or thread or loose table, optional
        ]=]
        isuntouched: ( object: Closure | Loose | thread? ) -> boolean,
        --[=[
            a value read off the stack of a live call level
            @param level which frame, counted from the caller
            @param index one slot when given, the whole frame when left out
        ]=]
        getstack: (
            level: number,
            index: number?
        ) -> any | { any },
        --[=[
            one upvalue of a closure, or of the closure at a call level
            @param target the closure, or a level counted from the caller
            @param index the position in the upvalue list, counting from 1
            @note: yields name then value, the docs page shows only the value
        ]=]
        getupvalue: (
            target: Closure | number,
            index: number
        ) -> ( string, any ),
        --[=[
            the value of every upvalue in list order, names left out
            @param target the closure, or a level counted from the caller
        ]=]
        getupvalues: ( target: Closure | number ) -> { any },
        --[=[
            whether a call level resolves against the current stack
            @param level the frame to test, counted from the caller
        ]=]
        isvalidlevel: ( level: number ) -> boolean,
        --[=[
            the same test as isvalidlevel under the other name
        ]=]
        validlevel: ( level: number ) -> boolean,
        --[=[
            overwrites one entry of the constant table of a function
            @param index the position to overwrite, counting from 1
            @param replacement the value the bytecode reads back from then on
        ]=]
        setconstant: (
            target: DebugTarget,
            index: number,
            replacement: any
        ) -> (),
        --[=[
            pushes a record back onto a closure in the shape getinfo returns
            @param info the loose record to take the fields from
        ]=]
        setinfo: (
            func: Closure,
            info: Loose
        ) -> (),
        --[=[
            the name a closure reports, which is the name a stack trace shows
            @param target the closure, or a level counted from the caller
        ]=]
        setname: (
            target: Closure | number,
            name: string
        ) -> (),
        --[=[
            decides whether this object is hidden from stack traces
            @param object the closure or thread or loose table to mark, a bare
              boolean also sits in this position
            @param safe the state to store on it
        ]=]
        setsafeenv: (
            object: Closure | Loose | thread | boolean,
            safe: boolean?
        ) -> (),
        --[=[
            the untouched counterpart of setsafeenv, same two positions
            @param object the closure or thread or loose table to mark, a bare
              boolean also sits in this position
            @param safe the state to store on it
        ]=]
        setuntouched: (
            object: Closure | Loose | thread | boolean,
            safe: boolean?
        ) -> (),
        --[=[
            overwrites one slot on the stack of a live call level
            @param level which frame, counted from the caller
            @param index which slot inside that frame
        ]=]
        setstack: (
            level: number,
            index: number,
            replacement: any
        ) -> (),
        --[=[
            replaces what an upvalue holds, which every closure sharing that
            upvalue then reads
            @param target the closure, or a level counted from the caller
            @param index the position in the upvalue list, counting from 1
        ]=]
        setupvalue: (
            target: Closure | number,
            index: number,
            replacement: any
        ) -> (),
}

--[=[ debug aliases ]=]


--[=[
    each debug member is also reachable as a bare global
    @note: getupvalue yields name then value, the docs page shows only the value
]=]

--[=[
    the bare name for debug.getcallstack, same function, no prefix
]=]
declare function getcallstack(
    offset: number?
): { Loose }
--[=[
    the bare name for debug.getconstant
]=]
declare function getconstant(
    target: DebugTarget,
    index: number
): any
--[=[
    the bare name for debug.getconstants
]=]
declare function getconstants(
    target: DebugTarget
): { any }
--[=[
    the bare name for debug.getinfo, the record still depends on the what string
]=]
declare function getinfo(
    target: DebugTarget,
    what: string?
): Loose
--[=[
    the bare name for debug.getproto
]=]
declare function getproto(
    target: DebugTarget,
    index: number,
    active: boolean?
): ProtoProxy | { Closure }
--[=[
    the bare name for debug.getprotos
]=]
declare function getprotos(
    target: DebugTarget
): { ProtoProxy }
--[=[
    the bare name for debug.getregistry, getreg is another name for the same
    table
]=]
declare function getregistry( ): { [ any ]: any }
--[=[
    the bare name for debug.getsafeenv
]=]
declare function getsafeenv(
    object: Closure | Loose | thread?
): boolean
--[=[
    the bare name for debug.isuntouched
]=]
declare function isuntouched(
    object: Closure | Loose | thread?
): boolean
--[=[
    the bare name for debug.getstack
]=]
declare function getstack(
    level: number,
    index: number?
): any | { any }
--[=[
    the bare name for debug.getupvalue
]=]
declare function getupvalue(
    target: Closure | number,
    index: number
): ( string, any )
--[=[
    the bare name for debug.getupvalues
]=]
declare function getupvalues(
    target: Closure | number
): { any }
--[=[
    the bare name for debug.isvalidlevel
]=]
declare function isvalidlevel(
    level: number
): boolean
--[=[
    the bare name for debug.validlevel, so a third spelling of one test
]=]
declare function validlevel(
    level: number
): boolean
--[=[
    the bare name for debug.setconstant
]=]
declare function setconstant(
    target: DebugTarget,
    index: number,
    replacement: any
): ()
--[=[
    the bare name for debug.setinfo
]=]
declare function setinfo(
    func: Closure,
    info: Loose
): ()
--[=[
    the bare name for debug.setname
]=]
declare function setname(
    target: Closure | number,
    name: string
): ()
--[=[
    the bare name for debug.setsafeenv
]=]
declare function setsafeenv(
    object: Closure | Loose | thread | boolean,
    safe: boolean?
): ()
--[=[
    the bare name for debug.setuntouched
]=]
declare function setuntouched(
    object: Closure | Loose | thread | boolean,
    safe: boolean?
): ()
--[=[
    the bare name for debug.setstack
]=]
declare function setstack(
    level: number,
    index: number,
    replacement: any
): ()
--[=[
    the bare name for debug.setupvalue
]=]
declare function setupvalue(
    target: Closure | number,
    index: number,
    replacement: any
): ()

--[=[ drawing ]=]


--[=[
    a literal class name picks the matching shape out of the overloads below, so
    the properties that complete depend on the string
    @note: there is deliberately no plain string overload, a misspelled class
      name should fail in the editor rather than hand back an untyped handle
    @example
        local ring = Drawing.new'Circle';
              ring.Radius = 50;
              ring.Visible = true;
]=]
declare Drawing: {
        new: ( className: 'Line' ) -> DrawingLine,
} & {
        new: ( className: 'Text' ) -> DrawingText,
} & {
        new: ( className: 'Image' ) -> DrawingImage,
} & {
        new: ( className: 'Circle' ) -> DrawingCircle,
} & {
        new: ( className: 'Square' ) -> DrawingSquare,
} & {
        new: ( className: 'Triangle' ) -> DrawingTriangle,
} & {
        new: ( className: 'Quad' ) -> DrawingQuad,
} & {
        new: ( className: 'Font' ) -> DrawingFont,
} & {
        new: ( className: 'Shader' ) -> DrawingShader,
} & {
        Fonts: {
            UI: number,
            System: number,
            Plex: number,
            Monospace: number,
        },
}

--[=[
    the render helpers accept a typed shape handle or one built at runtime, so
    the editor does not narrow the property or the value
    @param className a literal name or any string off DrawClass
    @return a generic handle whose members are not shape checked
]=]
declare function createrenderobj(
    className: DrawClass | string
): DrawingObject

--[=[
    the same builder under its longer name, and a known shape still reads better
    through the literal class names on Drawing.new
    @param className a literal name or any string off DrawClass
    @return a generic handle whose members are not shape checked
]=]
declare function createrenderobject(
    className: DrawClass | string
): DrawingObject

--[=[
    drops the handles the render layer is holding, so a drawing made through the
    helpers can be let go with no per object release
]=]
declare function cleardrawcache( ): ()

--[=[
    reads a property by name, which is the way to reach one the shape tables
    leave out, and it is the read half of setrenderproperty
    @param drawing a typed handle or a runtime built object or an Instance
    @param property the exact member name as the runtime spells it
    @return the value with no type behind it, so a wrong name reads nil
]=]
declare function getrenderproperty(
    drawing: DrawingBase | DrawingObject | Instance,
    property: string
): any

--[=[
    sorts a handle from an Instance before a call that has to branch on which
    kind it got
    @param object a typed handle or a runtime built object or an Instance
]=]
declare function isrenderobj(
    object: DrawingBase | DrawingObject | Instance
): boolean

--[=[
    writes a property by name and exists for the names the shape tables leave
    out, and a name the runtime lacks is dropped at paint time
    @param drawing a typed handle or a runtime built object or an Instance
    @param property the exact member name as the runtime spells it
    @param value whatever that member takes, nothing checks the pairing
]=]
declare function setrenderproperty(
    drawing: DrawingBase | DrawingObject | Instance,
    property: string,
    value: any
): ()

--[=[ drawing immediate ]=]


--[=[
    the immediate mode calls live on a table rather than as bare globals, and
    they draw once per frame instead of owning a persistent object
]=]
declare DrawingImmediate: {
        --[=[
            the signal the immediate calls hang their output off
            @param zIndex when given orders this slot against others
            @return a signal to connect before issuing the calls
        ]=]
        GetPaint: ( zIndex: number? ) -> PsmSignal,

        --[=[
            issue every call from inside a GetPaint handler each frame, the
            geometry is gone at the next paint
            @param opacity fades the stroke apart from the color alpha
        ]=]
        Line: (
            from: Vector2,
            to: Vector2,
            color: Color3,
            opacity: number,
            thickness: number
        ) -> (),
        --[=[
            the ring is rebuilt at every paint rather than kept as an object
            @param numSides straight runs approximating the ring
            @param opacity fades the stroke apart from the color alpha
        ]=]
        Circle: (
            center: Vector2,
            radius: number,
            color: Color3,
            opacity: number,
            numSides: number,
            thickness: number
        ) -> (),
        --[=[
            fills the disc, so there is no stroke thickness to pass
            @param numSides straight runs approximating the disc
            @param opacity fades the fill apart from the color alpha
        ]=]
        FilledCircle: (
            center: Vector2,
            radius: number,
            color: Color3,
            numSides: number,
            opacity: number
        ) -> (),
        --[=[
            three points close a path per frame and nothing is kept between them
            @param opacity fades the stroke apart from the color alpha
        ]=]
        Triangle: (
            pointA: Vector2,
            pointB: Vector2,
            pointC: Vector2,
            color: Color3,
            opacity: number,
            thickness: number
        ) -> (),
        --[=[
            the filled form takes no thickness, so the opacity lands last here
            @param opacity fades the fill apart from the color alpha
        ]=]
        FilledTriangle: (
            pointA: Vector2,
            pointB: Vector2,
            pointC: Vector2,
            color: Color3,
            opacity: number
        ) -> (),
        --[=[
            topLeft names the corner, not the middle of the box
            @param rounding softens the corners of the outline
            @param opacity fades the stroke apart from the color alpha
        ]=]
        Rectangle: (
            topLeft: Vector2,
            size: Vector2,
            color: Color3,
            opacity: number,
            rounding: number,
            thickness: number
        ) -> (),
        --[=[
            the filled form takes no thickness, so the opacity lands early here
            @param rounding softens the corners of the fill
            @param opacity fades the fill apart from the color alpha
        ]=]
        FilledRectangle: (
            topLeft: Vector2,
            size: Vector2,
            color: Color3,
            opacity: number,
            rounding: number
        ) -> (),
        --[=[
            four points close the path per frame instead of owning an object
            @param opacity fades the stroke apart from the color alpha
        ]=]
        Quad: (
            pointA: Vector2,
            pointB: Vector2,
            pointC: Vector2,
            pointD: Vector2,
            color: Color3,
            opacity: number,
            thickness: number
        ) -> (),
        --[=[
            the four corners filled, so no thickness is taken
            @param opacity fades the fill apart from the color alpha
        ]=]
        FilledQuad: (
            pointA: Vector2,
            pointB: Vector2,
            pointC: Vector2,
            pointD: Vector2,
            color: Color3,
            opacity: number
        ) -> (),
        --[=[
            nothing persists between frames, so redraw the string every paint
            @param font a number from Drawing.Fonts rather than a font name
            @param center reads position as the middle of the string
            @param opacity fades the glyphs apart from the color alpha
        ]=]
        Text: (
            position: Vector2,
            font: number,
            fontSize: number,
            color: Color3,
            opacity: number,
            text: string,
            center: boolean
        ) -> (),
        --[=[
            the outline carries its own color and its own opacity apart from the
            fill arguments
            @param font a number from Drawing.Fonts rather than a font name
            @param center reads position as the middle of the string
            @param opacity fades the glyphs apart from the color alpha
        ]=]
        OutlinedText: (
            position: Vector2,
            font: number,
            fontSize: number,
            color: Color3,
            opacity: number,
            outlineColor: Color3,
            outlineOpacity: number,
            text: string,
            center: boolean
        ) -> (),
}

--[=[ environment ]=]


--[=[
    keeps the gc entries whose fields match a plain table of option keys
    @param filterType function or table, selects which key set below applies
    @param filterOptions function: Name, Hash, Environment, StartLine,
      Constants, Upvalues, IgnoreExecutor. table: Keys, Values, KeyValuePairs,
      Metatable
    @param filterOne stop at the first match rather than collecting all
]=]
declare function filtergc(
    filterType: string,
    filterOptions: Loose,
    filterOne: boolean?
): { any }

--[=[
    every value the collector can reach right now with closures included
    @param includeTables bring table values into the result set
]=]
declare function getgc(
    includeTables: boolean?
): { any }

--[=[
    the globals that injected scripts run with instead of the ones the game uses
]=]
declare function getgenv( ): { [ string ]: any }

--[=[
    the engine registry where values are addressed by handle instead of by name
]=]
declare function getreg( ): { [ any ]: any }

--[=[
    the real environment the game itself runs in rather than the injected one
]=]
declare function getrenv( ): { [ string ]: any }

--[=[
    the environment a single script runs in where its own locals live
]=]
declare function getsenv(
    script: BaseScript
): { [ any ]: any }

--[=[
    the environment a thread is running in
    @param thread a running coroutine rather than the function that created it
]=]
declare function gettenv(
    thread: thread?
): { [ string ]: any }

--[=[ filesystem ]=]


--[=[
    adds to the end of a file instead of replacing it
    @param file path relative to the executor workspace
]=]
declare function appendfile(
    file: string,
    contents: string
): ()

--[=[
    removes one file while a folder needs delfolder
    @param file relative to the executor workspace
]=]
declare function delfile(
    file: string
): ()

--[=[
    removes a folder from the executor workspace
    @param path the folder to remove
]=]
declare function delfolder(
    path: string
): ()

--[=[
    runs a file and gives back whatever that chunk returns
    @param file path inside the executor workspace
]=]
declare function dofile(
    file: string
): any

--[=[
    true when the path names a file rather than a folder
    @param path relative to the executor workspace
]=]
declare function isfile(
    path: string
): boolean

--[=[
    true when the path names a folder rather than a file
]=]
declare function isfolder(
    path: string
): boolean

--[=[
    the entries held inside one folder
    @param path folder to read, relative to the executor workspace
    @return one string per entry
]=]
declare function listfiles(
    path: string
): { string }

--[=[
    compiles a file without running it
    @param file path inside the executor workspace
    @param chunkname the name the chunk carries in error text
    @return the closure plus the failure message when it does not compile
]=]
declare function loadfile(
    file: string,
    chunkname: string?
): ( Closure?, string? )

--[=[
    creates a folder under the executor workspace
]=]
declare function makefolder(
    path: string
): ()

--[=[
    a file read as text in one call
    @param file path inside the executor workspace
    @return the whole contents as a single string
]=]
declare function readfile(
    file: string
): string

--[=[
    replaces the whole file where appendfile adds to it
    @param file path inside the executor workspace
    @param contents the entire new body of the file
]=]
declare function writefile(
    file: string,
    contents: string
): ()

--[=[ input ]=]


--[=[
    true while the game window is the focused window
    @return false when some other window holds the focus
]=]
declare function isrbxactive( ): boolean

--[=[
    holds a key down until keyrelease lifts it
    @param keyCode raw keycode number rather than an Enum.KeyCode value
]=]
declare function keypress(
    keyCode: number
): ()

--[=[
    lifts a key that keypress is still holding
    @param keyCode raw keycode number rather than an Enum.KeyCode value
]=]
declare function keyrelease(
    keyCode: number
): ()

--[=[
    a press and release pair in a single call
    @param keyCode raw keycode number rather than an Enum.KeyCode value
]=]
declare function keytap(
    keyCode: number
): ()

--[=[
    press and release the left button in a single call
]=]
declare function mouse1click( ): ()

--[=[
    holds the left button down and only means something with mouse1release
]=]
declare function mouse1press( ): ()

--[=[
    lifts the left button that mouse1press put down
]=]
declare function mouse1release( ): ()

--[=[
    press and release the right button in a single call
]=]
declare function mouse2click( ): ()

--[=[
    holds the right button down and only means something with mouse2release
]=]
declare function mouse2press( ): ()

--[=[
    lifts the right button that mouse2press put down
]=]
declare function mouse2release( ): ()

--[=[
    moves the wheel instead of a button
    @param scroll a signed wheel amount where the sign picks the direction
]=]
declare function mousescroll(
    scroll: number
): ()

--[=[
    places the pointer at a fixed position rather than shifting it
]=]
declare function mousemoveabs(
    x: number,
    y: number
): ()

--[=[
    shifts the pointer away from where it already is
]=]
declare function mousemoverel(
    x: number,
    y: number
): ()

--[=[ instance ]=]


--[=[
    replays a detector click inside the local client, the server only hears it
    when the instance is replicated and the call is whitelisted
    @param distance how far the pointer is reported from the detector
    @param signal which detector signal fires, engine default when omitted
]=]
declare function fireclickdetector(
    clickDetector: ClickDetector,
    distance: number?,
    signal: string?
): ()

--[=[
    replays the prompt locally under the same replication rule as the other fire
    helpers, no distance and no signal argument is offered here
]=]
declare function fireproximityprompt(
    proximityPrompt: ProximityPrompt
): ()

--[=[
    raises the touch pair between two parts on the local client
    @param touch true starts the contact and false ends it
]=]
declare function firetouchinterest(
    source: Instance,
    target: Instance,
    touch: boolean
): ()

--[=[
    the function bound to a signal property read straight off the instance
    @param property name of the property holding the handler
    @return the closure when one is bound, nil for a plain value
]=]
declare function getcallbackvalue(
    instance: Instance,
    property: string
): Closure?

--[=[
    the asset id string that points at a file on disk
    an id rather than a path is what a Sound or ImageLabel property will accept
    @param filePath file addressed relative to the executor workspace
]=]
declare function getcustomasset(
    filePath: string
): string

--[=[
    a gui container that lives outside the game tree
    ui parented here is not something the server side ever walks
]=]
declare function gethui( ): Instance

--[=[
    walks every instance the client is holding at the moment of the call
    @return flat array instead of a hierarchy, so the result gets filtered
]=]
declare function getinstances( ): { Instance }

--[=[
    the instances the client holds that have no parent
    @return flat array of the objects a GetDescendants walk cannot reach
]=]
declare function getnilinstances( ): { Instance }

--[=[
    what already sits on the RenderStepped connection list
    @return loose entries, read them before adding another connection
]=]
declare function getrendersteppedlist( ): { Loose }

--[=[ metatable ]=]


--[=[
    the method name of the namecall that is in flight
    only valid inside the __namecall hook that the call passes through
    elsewhere there is nothing to report, which is why the result is optional
]=]
declare function getnamecallmethod( ): string?

--[=[
    the metatable behind a value even when its protection blocks a normal read
    @return nil when the value never had one
]=]
declare function getrawmetatable(
    object: any
): Loose?

--[=[
    wraps an existing metatable without dropping the other entries, which a
    manual getrawmetatable plus setrawmetatable pair loses
    @param method the metamethod to replace, __namecall in the example below
    @return the handler that was in place so the hook can call through to it
    @example
        local namecall = hookmetamethod(
            game,
            '__namecall',
            newcclosure( function( ... )
                if getnamecallmethod( ) == 'FireServer' then
                    return;
                end

                return namecall( ... );
            end )
        );
]=]
declare function hookmetamethod(
    object: any,
    method: string,
    hook: Closure
): Closure

--[=[
    the write lock state that the three setters control
    @return true while writes to the table are blocked
]=]
declare function isreadonly(
    object: Loose
): boolean

--[=[
    locks the table against writes
    this is the lasting one of the three setters, makewritable answers the
    reversible locks and has no documented effect on this one
]=]
declare function makereadonly(
    object: Loose
): ()

--[=[
    opens a table again after it was locked
    aimed at the lock setreadonly applies, the makereadonly lock is the one this
    cannot reach
]=]
declare function makewritable(
    object: Loose
): ()

--[=[
    changes the method name the running namecall reports
    @param method name getnamecallmethod hands back inside the same hook
]=]
declare function setnamecallmethod(
    method: string
): ()

--[=[
    replaces the metatable whole
    entries the old table held are gone unless the new one carries them too
    @return the metatable that was in place before
]=]
declare function setrawmetatable(
    object: any,
    meta: Loose
): Loose?

--[=[
    the write lock that can be reversed again
    @param readonly true blocks writes and false opens them back up
]=]
declare function setreadonly(
    object: Loose,
    readonly: boolean
): ()

--[=[ miscellaneous ]=]


--[=[
    empties the queue that queueonteleport feeds
    a teleport already underway is not stopped by this
]=]
declare function clearteleportqueue( ): ()

--[=[
    every coroutine the client has alive at the moment of the call
    the global form of the member psm carries under the same name
]=]
declare function getallthreads( ): { thread }

--[=[
    the value a fast flag holds on this client
    @param name the full flag name as the client registers it
]=]
declare function getfflag(
    name: string
): string

--[=[
    which kind of fast flag a name is registered as
    @param name the full flag name to look up
]=]
declare function getfflagtype(
    name: string
): string

--[=[
    the frame ceiling the client is holding itself to
    a setting rather than a measurement of the frames coming through
]=]
declare function getfpscap( ): number

--[=[
    an identifier drawn from the machine rather than from the account
    @return string that differs between installs
]=]
declare function gethwid( ): string

--[=[
    the object data the client keeps against a content id
    @param asset id to inspect rather than one to load
]=]
declare function getobjects(
    asset: string
): Loose

--[=[
    a get for the cases where only the reply matters
    @param url the full address including the scheme
]=]
declare function httpget(
    url: string
): Loose

--[=[
    what the environment reports about itself to a script that asks
    @return two strings, the name first and the build label second
]=]
declare function identifyexecutor( ): ( string, string )

--[=[
    a desktop dialog that waits for an answer before the thread continues
    @param flags selects the buttons and the icon the dialog shows
    @return which button closed the dialog
]=]
declare function messagebox(
    text: string,
    caption: string,
    flags: number
): number

--[=[
    parks a source string so it runs again after the next teleport
    @param source script text held until the new place has loaded
]=]
declare function queueonteleport(
    source: string
): ()

--[=[
    throws on a transport failure rather than returning a failed response, so a
    call that leaves the machine wants pcall around it
    @param options url, method, body, headers and cookies for the call
    @return the response object, an error status still arrives as a response
]=]
declare function request(
    options: HttpRequest
): HttpResponse

--[=[
    the loose overload exists because a table with optional keys cannot unify
    with pcalls type pack, without this line every pcall( request, { } ) reports
    a bogus error about an optional field type
    @note: the typed overload above is tried first, so a mistyped key still
      errors when request is called directly
]=]
declare function request(
    options: Loose
): HttpResponse

--[=[
    writes a tree of instances out to a file in the executor workspace
    @param object root of what to write, the client tree when omitted
    @param options file name, decompile behaviour and thread limits
]=]
declare function saveinstance(
    object: Instance?,
    options: SaveInstanceOptions?
): ()
declare function saveinstance(
    object: Instance?,
    options: Loose?
): ()

--[=[
    puts text on the ordinary desktop clipboard
    setrbxclipboard is the variant that goes through the engine side
]=]
declare function setclipboard(
    text: string
): ()

--[=[
    overwrites a fast flag on this client only
    @param fflag the full flag name to replace
    @param value replacement getfflag reads back afterwards
]=]
declare function setfflag(
    fflag: string,
    value: any
): ()

--[=[
    sets the ceiling getfpscap reports back
    @param cap target frames per second for the client
]=]
declare function setfpscap(
    cap: number
): ()

--[=[
    puts text on the clipboard the engine itself reads
    use it when the game side is what has to see the value
]=]
declare function setrbxclipboard(
    text: string
): ()

--[=[
    the http surface on a table next to the bare global of the same name
]=]
declare http: {
        --[=[
            the same call as the bare global including the throw on a transport
            failure
            @param options url, method, body, headers and cookies for the call
            @return the response object, an error status still arrives as one
        ]=]
        request: ( options: HttpRequest ) -> HttpResponse,
}

--[=[
    psm carries part of the surface on a table instead of as a bare global
]=]
declare psm: {
        --[=[
            the thread list through the library table rather than the global
            @return the same coroutines the bare getallthreads reports
        ]=]
        getallthreads: ( ) -> { thread },
}

--[=[ oth ]=]


--[=[
    a hook pair and the thread helpers that go with it
    the thread helpers exist so a hook can tell its own reentry from a caller
    thread before deciding to run engine code
]=]
declare oth: {
        --[=[
            the thread running before a hook took over rather than the one
            running the callback now
        ]=]
        get_original_thread: ( ) -> thread,
        --[=[
            the callback underneath the current hook and the one to reach for
            when the real body should still run
        ]=]
        get_root_callback: ( ) -> Closure,
        --[=[
            installs a hook in this table so the thread helpers can name it
            @param target the closure that gets intercepted
            @param hook the closure that runs in its place
        ]=]
        hook: (
            target: Closure,
            hook: Closure
        ) -> (),
        --[=[
            true when the code running now arrived through a hook so a reentry
            can be spotted before engine code runs again
        ]=]
        is_hook_thread: ( ) -> boolean,
        --[=[
            takes the hook off a closure installed here
            @param target the hooked closure and not the hook
        ]=]
        unhook: ( target: Closure ) -> (),
}


--[=[ psm signal ]=]


--[=[
    the signal shape that the WebSocket event fields carry and that both
    constructors here hand back
]=]
declare PsmSignal: {
        --[=[
            a fresh signal with nothing connected yet
            @note: a connection made through it needs Disconnect by hand
        ]=]
        new: ( ) -> PsmSignal,
}

--[=[
    the second name for the constructor above and it hands back the identical
    shape
]=]
declare Signal: {
        --[=[
            makes what PsmSignal.new makes
            @note: a connection made through it needs Disconnect by hand
        ]=]
        new: ( ) -> PsmSignal,
}


--[=[ raknet ]=]


--[=[
    hooks the traffic in both directions and pushes packets out
    @note: AsBuffer AsString and AsArray on the packet are fields rather than
      calls
]=]
declare raknet: {
        --[=[
            runs on every incoming packet before the game reads it
            @param callback gets the packet and calls Block to drop it
        ]=]
        add_receive_hook: ( callback: ( packet: RakNetPacket ) -> () ) -> (),
        --[=[
            runs on every outgoing packet before it leaves
            @param callback gets the packet and calls Block to stop the send
        ]=]
        add_send_hook: ( callback: ( packet: RakNetPacket ) -> () ) -> (),
        --[=[
            stops a receive hook that is still installed
            @param callback must be the exact function value that was added and
              not a rebuilt copy of it
        ]=]
        remove_receive_hook: ( callback: Closure ) -> (),
        --[=[
            stops a send hook that is still installed
            @param callback must be the exact function value that was added and
              not a rebuilt copy of it
        ]=]
        remove_send_hook: ( callback: Closure ) -> (),
        --[=[
            puts a packet on the wire from this client
            @param packet the bytes or loose table handed to the transport
            @param priority optional transport knob for how it competes
            @param reliability optional transport knob for redelivery
            @param orderingChannel optional transport knob for stream order
        ]=]
        send: (
            packet: buffer | Loose | string,
            priority: number?,
            reliability: number?,
            orderingChannel: number?
        ) -> (),
}

--[=[ reflection ]=]


--[=[
    the property value as a string rather than as a live value
    @param base64 optional flag whose effect is not documented
]=]
declare function getbspval(
    instance: Instance,
    property: string,
    base64: boolean?
): string

--[=[
    name keyed dump of the properties kept off the scriptable list
    @return one entry per hidden property with the name as the key
]=]
declare function gethiddenproperties(
    instance: Instance
): { [ string ]: any }

--[=[
    read one hidden property by name
    @return the value and a flag saying whether the name resolved
      that flag is the cheap way to test a property without erroring
]=]
declare function gethiddenproperty(
    instance: Instance,
    property: string
): ( any, boolean )

--[=[
    collision mesh data read off a TriangleMeshPart
    @return a pair of strings describing that mesh
]=]
declare function getpcd(
    triangleMeshPart: Instance
): ( string, string )

--[=[
    the scriptable properties as a name keyed table
    @return keys are property names and anything missing sits in the hidden list
]=]
declare function getproperties(
    instance: Instance
): { [ string ]: any }

--[=[
    a duration read from the prompt given
    @return a seconds value and the docs do not say whether it is the hold
      time or the cooldown
]=]
declare function getproximitypromptduration(
    proximityPrompt: ProximityPrompt
): number

--[=[
    no player argument so this answers for the local client
    @return the radius the client is simulating at
]=]
declare function getsimulationradius( ): number

--[=[
    replication ownership for a single instance
    @return true when the local client is the owner of it
]=]
declare function isnetworkowner(
    instance: Instance
): boolean

--[=[
    checks one property name rather than the whole instance
    pairs with setscriptable which flips the same flag
]=]
declare function isscriptable(
    instance: Instance,
    property: string
): boolean

--[=[
    write a property the scriptable list does not carry
    @return a success flag for the write
]=]
declare function sethiddenproperty(
    instance: Instance,
    property: string,
    value: any
): boolean

--[=[
    writes the duration onto the prompt given
    @param duration read back by getproximitypromptduration
]=]
declare function setproximitypromptduration(
    proximityPrompt: ProximityPrompt,
    duration: number
): ()

--[=[
    flips the scriptable flag on one property name
    @param scriptable pass false to pull the property off the scriptable list
]=]
declare function setscriptable(
    instance: Instance,
    property: string,
    scriptable: boolean
): ()

--[=[
    sets the radius read back by getsimulationradius
    @param simulationRadius the distance applied to the local client
]=]
declare function setsimulationradius(
    simulationRadius: number
): ()

--[=[ regex ]=]


--[=[
    the engine regex dialect drives every member here
    a handle made by new does the matching while Escape only prepares text
]=]
declare Regex: {
        --[=[
            escapes metacharacters so plain text can be embedded in a
              larger pattern
        ]=]
        Escape: ( contents: string ) -> string,

        --[=[
            compiles a pattern into a handle whose Match returns one match
              object and whose MatchMany returns a loose collection
        ]=]
        new: ( pattern: string ) -> RegexHandle,
}

--[=[ script ]=]


--[=[
    source recovered from a script or a closure or an id
    @return text that is not guaranteed to round trip back into running code
]=]
declare function decompile(
    target: BaseScript | Closure | string
): string

--[=[
    the bytecode behind a closure
    @param target a closure so a script has to reach getscriptclosure first
]=]
declare function dumpbytecode(
    target: Closure
): string

--[=[
    the script that pulled this call into running
    @return nil when nothing above on the stack belongs to a script
]=]
declare function getcallingscript( ): BaseScript?

--[=[
    every ModuleScript the client has already required
    @return a module reached here has already run its body once
]=]
declare function getloadedmodules( ): { ModuleScript }

--[=[
    the scripts the client has running right now
    @return the type is BaseScript so local scripts and modules both appear
]=]
declare function getrunningscripts( ): { BaseScript }

--[=[
    bytecode for a script reached straight from the script itself
    dumpbytecode wants a closure where this wants the BaseScript
]=]
declare function getscriptbytecode(
    script: BaseScript
): string

--[=[
    the runtime closure a script compiles down to
    this is the value the closure taking functions want
]=]
declare function getscriptclosure(
    script: BaseScript
): Closure

--[=[
    the script a thread is running inside
    @return nil for a thread that belongs to no script
]=]
declare function getscriptfromthread(
    thread: thread
): BaseScript?

--[=[
    a hash over the script usable as a change check
    compare hashes instead of pulling the whole source back
]=]
declare function getscripthash(
    script: BaseScript
): string

--[=[
    every script this client can see right now
    @return BaseScript entries for the scripts present on this client
]=]
declare function getscripts( ): { BaseScript }

--[=[
    the thread a script is running on
    @return nil when the script has no live thread at that moment
]=]
declare function getscriptthread(
    script: BaseScript
): thread?

--[=[
    which protection level the current thread sits at
    @return the number setthreadidentity takes back
]=]
declare function getthreadidentity( ): number

--[=[
    identity decides which protections a call may cross
    2 is the plugin level and the usual target for engine only members
    @param identity the level the thread runs at from here on
]=]
declare function setthreadidentity(
    identity: number
): ()

--[=[ signal ]=]


--[=[
    whether a signal is allowed to replicate at all
    the check to make before reaching for replicatesignal
]=]
declare function cansignalreplicate(
    signal: RBXScriptSignal
): boolean

--[=[
    firesignal runs the local connections only
    use replicatesignal when the point is to reach the server
    @param ... the arguments handed to each connection
]=]
declare function firesignal(
    signal: RBXScriptSignal,
    ...: any
): ()

--[=[
    a single connection on the signal picked by position
    @param index which entry in the connection list
]=]
declare function getconnection(
    signal: RBXScriptSignal,
    index: number
): SignalConnection

--[=[
    the connections bound to a signal as connection objects
    each one carries a Disable and Enable pair along with Disconnect
]=]
declare function getconnections(
    signal: RBXScriptSignal
): { SignalConnection }

--[=[
    the argument names a signal fires with as plain strings
    for the richer view use getsignalargumentsinfo
]=]
declare function getsignalarguments(
    signal: RBXScriptSignal
): { string }

--[=[
    describes what a signal fires with
    @return one entry per argument and the entries stay loose tables
]=]
declare function getsignalargumentsinfo(
    signal: RBXScriptSignal
): { Loose }

--[=[
    the signals this client is allowed to replicate
    @return entries carry a parent name and an event name
]=]
declare function getsignalwhitelist( ): { SignalWhitelistInfo }

--[=[
    the pair of firesignal that attempts to reach the server
    firesignal only runs the connections sitting on this client
    @param ... the arguments delivered with the signal
]=]
declare function replicatesignal(
    signal: RBXScriptSignal,
    ...: any
): ()

--[=[ websocket ]=]


--[=[
    sockets opened from the client through connect or through new
    OnMessage and OnClose on a socket are PsmSignal objects so a connection
      has to be disconnected by hand rather than dropped with the socket
]=]
declare WebSocket: {
        --[=[
            opens the socket to the url and hands back the live object
            @param url the destination address including its scheme
        ]=]
        connect: ( url: string ) -> WebSocket,

        --[=[
            builds a socket for the url and hands back the same object type
              as connect
            @param url the destination address the socket is opened against
        ]=]
        new: ( url: string ) -> WebSocket,
}

--[=[ aliases outside the docs ]=]


--[=[
    none of these names are on docs.potassium.pro and each one is unverified
    against the current build, old scripts reach for them so they stay declared
]=]

--[=[
    documented name for this pair is hookfunction with the same two closures in
    and the previously installed closure back
]=]
declare function hookfunc(
    target: Closure,
    hook: Closure
): Closure

--[=[
    nothing on the docs carries this name and the signature is the hookfunction
    shape with two closures in and one back
]=]
declare function replaceclosure(
    target: Closure,
    hook: Closure
): Closure

--[=[
    documented counterpart is getcallbackvalue which takes the same instance and
    property and returns the same optional closure
]=]
declare function getcallbackmember(
    instance: Instance,
    property: string
): Closure?

--[=[
    gethui is the documented getter with this Instance return and whether both
    point at the same container stays unverified
]=]
declare function get_hidden_gui( ): Instance

--[=[
    undocumented focus boolean and the nearest documented form is isrbxactive
]=]
declare function isgameactive( ): boolean

--[=[
    second undocumented focus boolean alongside isgameactive where the docs only
    carry isrbxactive
]=]
declare function iswindowactive( ): boolean

--[=[
    keytap is the documented name taking the same single argument
    @param keyCode raw virtual key code rather than an Enum.KeyCode value
]=]
declare function keyclick(
    keyCode: number
): ()

--[=[
    documented spelling is gethiddenproperty with the same instance and property
    in and the same value plus resolved flag back
]=]
declare function gethiddenprop(
    instance: Instance,
    property: string
): ( any, boolean )

--[=[
    documented spelling is sethiddenproperty and the boolean back says whether
    the write landed
]=]
declare function sethiddenprop(
    instance: Instance,
    property: string,
    value: any
): boolean

--[=[
    documented name is getpcd which takes the same TriangleMeshPart and returns
    the same two strings
]=]
declare function getpcdprop(
    triangleMeshPart: Instance
): ( string, string )

--[=[
    documented name is getnamecallmethod with the same optional string back
]=]
declare function get_namecall_method( ): string?

--[=[
    documented name is setnamecallmethod with the same single method string
]=]
declare function set_namecall_method(
    method: string
): ()

--[=[
    documented name is isreadonly with the same Loose table in and plain boolean
    back
]=]
declare function is_readonly(
    object: Loose
): boolean

--[=[
    documented name is setreadonly pairing with makereadonly and makewritable
    @param readonly boolean flag picking which direction the table moves
]=]
declare function set_readonly(
    object: Loose,
    readonly: boolean
): ()

--[=[
    documented name is clearteleportqueue which drops whatever queueonteleport
    staged
]=]
declare function clear_teleport_queue( ): ()

--[=[
    another undocumented route to clearteleportqueue and the one that keeps the
    queueonteleport naming
]=]
declare function clearqueueonteleport( ): ()

--[=[
    documented name is getfflag with the same flag name in and string value back
]=]
declare function get_fast_flag(
    name: string
): string

--[=[
    third undocumented spelling of the getfflag lookup
]=]
declare function getfastflag(
    name: string
): string

--[=[
    documented name is getfflagtype with the same string back describing the
    value type
]=]
declare function getfastflagtype(
    name: string
): string

--[=[
    documented name is gethwid with the same string back
]=]
declare function get_hwid( ): string

--[=[
    no documented name carries this one and gethwid is the only other string
    identity in the file while any shared source stays unverified
]=]
declare function get_user_identifier( ): string

--[=[
    documented name is identifyexecutor with the same two strings back
]=]
declare function getexecutorname( ): ( string, string )

--[=[
    documented name is httpget and this spelling only differs in capitalization
]=]
declare function HttpGet(
    url: string
): Loose

--[=[
    documented name is messagebox with the same three arguments and number back
    and the async suffix is all the signature shows
]=]
declare function messageboxasync(
    text: string,
    caption: string,
    flags: number
): number

--[=[
    documented name is queueonteleport with the same single source string
]=]
declare function queue_on_teleport(
    source: string
): ()

--[=[
    documented counterpart is request and the same options table and response
    table also appear as the request member on the http table
]=]
declare function http_request(
    options: HttpRequest
): HttpResponse

--[=[
    documented name is setclipboard with the same single text argument
]=]
declare function toclipboard(
    text: string
): ()

--[=[
    documented name is setfflag with the same flag string and any value
]=]
declare function setfastflag(
    fflag: string,
    value: any
): ()

--[=[
    nothing on the docs carries this name and both getscriptbytecode and
    decompile match the shape so the string back stays ambiguous
]=]
declare function dumpstring(
    script: BaseScript
): string

--[=[
    documented name is getscriptclosure with the same BaseScript in and Closure
    back
]=]
declare function getscriptfunction(
    script: BaseScript
): Closure

--[=[
    documented name is getthreadidentity and the number back is the protection
    level the running thread sits at
]=]
declare function getidentity( ): number

--[=[
    documented name is setthreadidentity with the same single number
    @param identity protection level to move the thread to
]=]
declare function setidentity(
    identity: number
): ()

--[=[
    the docs say identity rather than context and this getter reads the same
    protection level as getthreadidentity
]=]
declare function getthreadcontext( ): number

--[=[
    the docs say identity rather than context and this setter moves the same
    protection level as setthreadidentity
    @param identity level the thread should run at afterwards
]=]
declare function setthreadcontext(
    identity: number
): ()

--[=[
    underscore spelling of getthreadidentity from the script section
]=]
declare function get_thread_identity( ): number

--[=[
    underscore spelling of setthreadidentity
    @param identity level the thread ends up at
]=]
declare function set_thread_identity(
    identity: number
): ()

--[=[
    no documented counterpart and nothing in so the number back only implies a
    capability value sitting with the identity getters
]=]
declare function getthreadcaps( ): number
