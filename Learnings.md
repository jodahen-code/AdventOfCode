# Learnings

lua dicts have a sequence length of 0. You cannot sort them with table sort.

a table has two types of stuff. It has sequencable keys with ints. and indexable keys such as strings

local t = {10, 20, 30, foo = "bar"}

what gets iterated differs with
ipairs: iterates the sequencable int indexes

pairs which iterates everything in unspecified order.

\#t is 3 in this example





tables in lua are crazy. They have an array part and a dictionary part. That way table[1] could mean either the dict key 1 or the index at 1.




most elegant is to structure the project, so that every file include / require path works with running lua scripts from root

require searches in package paths with ? as replacement for the module name
io.open searches files from the cwd of the process . os.getenv("PWD")
