* =============================================================================
* Stata/<Analysis>/003-Data-paths.do
* Reads this project's data locations from a paths file kept outside the
* project, and sets the globals $SOURCE, $DERIVED, $WORK, $SHARE_DATA, and
* $MPLUS, plus one global for each SOURCE_<NAME> key, such as $SOURCE_HRS.
*
* The paths file is ~/.agentkit/data_paths/<Project>.txt, where <Project> is
* the name of the project root folder. Set the environment variable
* AGENTKIT_DATA_PATHS to use a different folder. The file holds one KEY=path
* line per location, the same file the R helper reads. Agents never read it.
* RULES_AND_LOGS/DATA_KEYS.md in the project says what each key holds.
*
* SOURCE and every SOURCE_<NAME> key are source keys: data as received, never
* written to. At least one must be filled in, and SOURCE may then be empty or
* left out. A SOURCE_<NAME> key may name a single file. DERIVED, WORK, and
* MPLUS must be filled in. SHARE_DATA must be present and may be empty.
* $AGENTKIT_SOURCE_KEYS lists the source keys filled in.
*
* This file does not check the paths file against DATA_KEYS.md. The R helper
* does that.
*
* Run this from the project root, after the driver sets the working
* directory there. Messages name the key that failed, never the location.
*
* Use: use "$SOURCE/hcap.dta", clear
*      use "$SOURCE_HRS", clear
* =============================================================================

version 16

local pwd = subinstr("`c(pwd)'", char(92), "/", .)
local proj = substr("`pwd'", strrpos("`pwd'", "/") + 1, .)

local home : env HOME
local dir : env AGENTKIT_DATA_PATHS
if "`dir'" == "" local dir "`home'/.agentkit/data_paths"
local pf "`dir'/`proj'.txt"

capture confirm file "`pf'"
if _rc {
    display as error "Data paths file not found: `pf'"
    display as error "Create it with one KEY=path line each for SOURCE, DERIVED, WORK, SHARE_DATA, and MPLUS,"
    display as error "plus a SOURCE_<NAME> line for each further source."
    exit 601
}

foreach k in SOURCE DERIVED WORK SHARE_DATA MPLUS {
    global `k' ""
    local seen_`k' 0
}
local srckeys ""

tempname fh
file open `fh' using "`pf'", read text
file read `fh' line
while r(eof) == 0 {
    local line = strtrim(`"`line'"')
    local eq = strpos(`"`line'"', "=")
    if `"`line'"' != "" & substr(`"`line'"', 1, 1) != "#" & `eq' > 1 {
        local key = strupper(strtrim(substr(`"`line'"', 1, `eq' - 1)))
        local val = strtrim(substr(`"`line'"', `eq' + 1, .))
        if substr(`"`val'"', 1, 1) == "~" local val = "`home'" + substr(`"`val'"', 2, .)
        if inlist("`key'", "SOURCE", "DERIVED", "WORK", "SHARE_DATA", "MPLUS") {
            global `key' `"`val'"'
            local seen_`key' 1
        }
        else if regexm("`key'", "^SOURCE_[A-Z0-9_]+$") {
            global `key' `"`val'"'
            local srckeys `srckeys' `key'
        }
        else {
            display as error "Data paths file has an unknown key: `key'. Use the five core keys or SOURCE_<NAME>."
            file close `fh'
            exit 198
        }
    }
    file read `fh' line
}
file close `fh'

foreach k in DERIVED WORK SHARE_DATA MPLUS {
    if !`seen_`k'' {
        display as error "Data paths file lacks a `k'= line: `pf'"
        exit 198
    }
}

foreach k in DERIVED WORK MPLUS {
    if `"${`k'}"' == "" {
        display as error "Data paths file leaves `k' empty."
        exit 198
    }
    mata: st_local("ok", strofreal(direxists(st_global("`k'"))))
    if !`ok' {
        display as error "The `k' location in `proj'.txt does not exist on this machine."
        display as error "Create it, or check that the drive holding the data is mounted."
        exit 601
    }
}

* Source keys: SOURCE must be a folder; a SOURCE_<NAME> key may be a folder
* or a single file. Each one filled in must already exist.
global AGENTKIT_SOURCE_KEYS ""
foreach k in SOURCE `srckeys' {
    if `"${`k'}"' == "" continue
    mata: st_local("isdir", strofreal(direxists(st_global("`k'"))))
    mata: st_local("isfile", strofreal(fileexists(st_global("`k'"))))
    if "`k'" == "SOURCE" local ok = `isdir'
    else local ok = `isdir' | `isfile'
    if !`ok' {
        display as error "The `k' location in `proj'.txt does not exist on this machine."
        display as error "Check that line, and check that the drive holding the data is mounted."
        exit 601
    }
    global AGENTKIT_SOURCE_KEYS $AGENTKIT_SOURCE_KEYS `k'
}
if `"$AGENTKIT_SOURCE_KEYS"' == "" {
    display as error "Data paths file fills in no source key. Fill in SOURCE or at least one SOURCE_<NAME> line."
    exit 198
}

if `"$SHARE_DATA"' != "" {
    mata: st_local("ok", strofreal(direxists(st_global("SHARE_DATA"))))
    if !`ok' {
        display as error "The SHARE_DATA location in `proj'.txt does not exist."
        exit 601
    }
}

display as text "Data locations loaded for project `proj'"
