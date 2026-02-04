#!/bin/bash
# Generate meeting prep document
# Usage: ./scripts/prep-meeting.sh [YYYY-MM-DD]

set -e

# Get meeting date (default to next Monday). Portable across macOS and Linux.
if [ -z "$1" ]; then
    MEETING_DATE=$(python3 -c "
from datetime import datetime, timedelta
d = datetime.now()
days_until_monday = (7 - d.weekday()) % 7
if days_until_monday == 0:
    days_until_monday = 7  # next Monday, not today
print((d + timedelta(days=days_until_monday)).strftime('%Y-%m-%d'))
")
else
    MEETING_DATE="$1"
fi

LAST_MEETING=$(python3 -c "
from datetime import datetime, timedelta
d = datetime.strptime('$MEETING_DATE', '%Y-%m-%d')
print((d - timedelta(days=14)).strftime('%Y-%m-%d'))
")

echo "Generating meeting prep for $MEETING_DATE"
echo "Covering period from $LAST_MEETING to today"
echo ""

# Create output directory
mkdir -p meetings/prep

# Call Claude to generate prep document
claude /meeting-prep \
  "Generate meeting prep document for $MEETING_DATE covering the period since $LAST_MEETING. Save to meetings/prep/$MEETING_DATE-prep.md"

echo ""
echo "✅ Meeting prep generated: meetings/prep/$MEETING_DATE-prep.md"
echo ""
echo "Next steps:"
echo "  1. Review and edit the prep document"
echo "  2. Send to advisor before meeting"