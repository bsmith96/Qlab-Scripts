use framework "Foundation"
use scripting additions

on run argv
	set libFile to (POSIX file (item 1 of argv)) as alias
	set utils to load script libFile
	set rows to current application's NSMutableArray's array()
	repeat with fp in rest of argv
		set srcFile to (POSIX file (fp as text)) as alias
		set meta to utils's getStandardScriptMetadataFromFile(srcFile)
		set noteText to utils's formatStandardScriptMetadataNonEmpty(meta)
		rows's addObject:(noteText as text)
	end repeat
	set payload to current application's NSJSONSerialization's dataWithJSONObject:rows options:0 |error|:(missing value)
	return (current application's NSString's alloc()'s initWithData:payload encoding:4) as text
end run
