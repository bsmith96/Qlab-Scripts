#!/bin/bash
# Test the production handlers without sending events to QLab.
set -eu
cd "$(dirname "$0")/../.."
{
  sed -n '/^on headingPlan(/,/^end headingPlan/p; /^on verifyPlacement(/,/^end isPlaced/p' 'Scripts/V4/Tools/Add Section Heading.applescript'
  cat <<'AS'
if headingPlan("section") is not {true, true} then error "section"
if headingPlan("before") is not {true, false} then error "before"
if headingPlan("after") is not {false, true} then error "after"
verifyPlacement({"start", "a", "end"}, "a", "start", true)
verifyPlacement({"start", "a", "end"}, "a", "end", false)
verifyPlacement({"x","start","a","b","end","y"}, "b", "end", false)
try
 verifyPlacement({"a","b","x","end"}, "b", "end", false)
on error
 return "V4 placement OK"
end try
error "Accepted a misplaced Memo"
AS
} | osascript -
