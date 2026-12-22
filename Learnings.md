# Learnings

lua dicts have a sequence length of 0. You cannot sort them with table sort.

a table has two types of stuff. It has sequencable keys with ints. and indexable keys such as strings

local t = {10, 20, 30, foo = "bar"}

what gets iterated differs with
ipairs: iterates the sequencable int indexes

pairs which iterates everything in unspecified order.

\#t is 3 in this example

only tables in lua are references. But still passed by reference value to a function

tables in lua are crazy. They have an array part and a dictionary part. That way table[1] could mean either the dict key 1 or the index at 1.

most elegant is to structure the project, so that every file include / require path works with running lua scripts from root

require searches in package paths with ? as replacement for the module name
io.open searches files from the cwd of the process . os.getenv("PWD")

Metatables control the behaviour of a type. tables and userdata have individual ones while other types share an instance of one.
It controls what happens with a type, when it is used in addition, comparisons, indexing, the length operator #,

Metatable is structured into keys: events and values: metamethods. So if the type is hit with some event, the corresponding metamethod fires

When Lua performs one of these operations over a value, it checks whether this value has a metatable with the corresponding event. If so, the value associated with that key (the metamethod) controls how Lua will perform the operation.

## closure variable capture

Lua Upvalues are the mechanism of why closures can capture variables.
The capture makes sure that used variables in the closure are still accessible whenever the closure gets called.
So even if a closure uses a variable that goes "out of scope" after the definition of the closure, it is kept alive by the closure so that wheever it gets called, the variable is available

Its a little bit like c static function variables. They live forever , but are only accessible in the scope of the function.

## package.path

My Env vars are not set for lua. Turns out the path is set from the luaconf.h file.

## package.loaded

**example for top level entries**

package:
debug:
io:
os:
_G:
utils.pretty_print:
coroutine:
utils.file:
utf8:
table:
math:
string:

What is _G ?

> [!IMPORTANT]
> List of loaded dlls with lua tables and functions.
> What is _G?
> it is where requre first searches for a module

## package.searchers

if require doesn't find the module inside the package.loaded it searches a loader for the module.
It is guided by the package.searchers

**example entries**

1: function: 0x5574ae604980
2: function: 0x5574ae6049c0
3: function: 0x5574ae604a00
4: function: 0x5574ae604a40

Those are the default searcher functions. The defaults are

1. Search in package.preload
2. Search in lua library using package.path
3. Search for Clibrary lua modules with package.cpath
4. all in one loader also at package.cpath

All searchers here return as an extra value the file name of where the module was found except for package.preload

The last 3 use package.searchpath to find module at certain paths

### But what is a loader?

It is a separate program or framework to load lua into an environment and make it executable

## What is luarocks
>
> the package manager for lua

## luals

### go to definition

Works, when luals' config .luarc.json has its workspace configured to find library lua files.

### @overload

To have luals active for the inspect class function of the luarocks package inspect I found a way with @overload. It is supposed to be used to declare the signature of a callable class.

## What is luajjit

## Iterators in lua

Are just functions. After keyword in comes a function, that gets called. Its return value is bound. The loop stops when
nil is returned


## No switch case in Lua, no problem
Instead of if elsing everything you can use a table. Keys are the "cases" and the values could be handler functions executing, when 
you match with key.


## classes work
Objects are just tables. But they have Class methods in their metamethods, their __index field.



