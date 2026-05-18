#!/usr/bin/env bash

HOURS=$(date +"%H")
MINUTES=$(date +"%M")
DAY=$(date +"%j")
DATE=$(date +"%d-%m-%Y")

function usage {
    echo "USAGE:"
    echo "  $0 <mode> [HH:MM|HH:MM dd-mm-YYYY|HH:MM dd-mm-yy|HH:MM dd-mm-|HH:MM dd-mm]"
    echo "  if date is provided as dd-mm-yy, current century will be pasted in"
    echo "  if date is provided as dd-mm or dd-mm-, current century year be pasted in"
    echo ""
    echo "MODES:"
    echo "  start - sets a new time period. will exit with non-zero code if previous session was not stopped"
    echo "  stop - stops an ongoing time period. will exit with non-zero code if previous session was not started"
    echo "  push - update current file to the repository"
    echo ""
    echo "note that .env file must be set up properly, as provided in the .env.example"
}

function is_leap_year {
    if (( ($1 % 4 == 0) && ($1 % 100 != 0 || $1 % 400 == 0) )); then
        return 0
    else
        return 1
    fi
}

function validate_hours {
    local HOURS="${1%:*}"

    if [[ ! "$HOURS" =~ ^[0-9]{2}$ ]]; then
        echo "failed to parse hours, expected int in range [0, 23], got '$HOURS' from time value '$1'" >&2
        return 1
    fi

    if (( HOURS > 23 )); then
        echo "failed to parse hours, expected int in range [0, 23], got '$HOURS' from time value '$1'" >&2
        return 1
    fi

    echo "$HOURS"
}

function validate_minutes {
    local MINUTES="${1#*:}"

    if [[ ! "$MINUTES" =~ ^[0-9]{2}$ ]]; then
        echo "failed to parse minutes, expected int in range [0, 59], got '$MINUTES' from time value '$1'" >&2
        return 1
    fi

    if (( MINUTES > 59 )); then
        echo "failed to parse minutes, expected int in range [0, 59], got '$MINUTES' from time value '$1'" >&2
        return 1
    fi

    echo "$MINUTES"
}

function validate_day {
    local DAY=$(echo "$1" | cut -d'-' -f1)

    if [[ ! "$DAY" =~ ^[0-9]{1,2}$ ]]; then
        echo "failed to parse day, expected integer in range [1,31], got '$DAY' from date value '$1'" >&2
        return 1
    fi

    if (( DAY < 1 || DAY > 31 )); then
        echo "failed to parse day, expected integer in range [1,31], got '$DAY' from date value '$1'" >&2
        return 1
    fi

    if (( $# == 2 )); then
        # if second argument was provided, check if DAY is bigger then it
        if (( DAY > $2 )); then
            echo "day is too big, expected integer in range [1,$2] for this month, got '$DAY'" >&2
            return 1
        fi
    fi

    echo "$DAY"
}

function validate_month {
    local MONTH=$(echo "$1" | cut -d'-' -f2)

    if [[ ! "$MONTH" =~ ^[0-9]{1,2}$ ]]; then
        echo "failed to parse month, expected integer in range [1,12], got '$MONTH' from date value '$1'" >&2
        return 1
    fi

    if (( MONTH < 1 || MONTH > 12 )); then
        echo "failed to parse month, expected integer in range [1,12], got '$MONTH' from date value '$1'" >&2
        return 1
    fi

    echo "$MONTH"
}

function validate_year {
    local YEAR=$(echo "$1" | cut -d'-' -f3)

    if [[ ! "$YEAR" =~ ^[0-9]{4}$ ]]; then
        echo "failed to parse year, expected 2 or 4 digits, got '$YEAR' from date value '$1'" >&2
        return 1
    fi

    echo "$YEAR"
}

if (( $# == 1 )); then
    echo "got 1 argument. defaulting to current datetime: $HOURS:$MINUTES $DATE, day of the year: $DAY"
fi

if (( $# == 2 )); then
    HOURS=$(validate_hours "$2") || exit 1
    MINUTES=$(validate_minutes "$2") || exit 1

    echo "got 2 arguments. set time to $HOURS:$MINUTES, date is $DATE, day of the year: $DAY"
fi

if (( $# == 3 )); then
    HOURS=$(validate_hours "$2") || exit 1
    MINUTES=$(validate_minutes "$2") || exit 1

    DATE=$3

    if [[ $DATE =~ ^[0-9]{1,2}-[0-9]{1,2}-[0-9]{2}$ ]]; then
        # if year was provided as a two digit int, add current century
        pos=${#DATE}-2
        DATE="${DATE:0:pos}$(date +"%C")${DATE:pos}"
    fi

    if [[ ! $DATE =~ ^[0-9]{1,2}-[0-9]{1,2}-[0-9]{4}$ ]]; then
        # if year was not provided, add current year
        declare DATE_YEARED
        [[ $DATE =~ ^[0-9]{1,2}-[0-9]{1,2} ]] && DATE_YEARED=$DATE-$(date +"%Y")
        [[ $DATE =~ ^[0-9]{1,2}-[0-9]{1,2}- ]] && DATE_YEARED=$DATE$(date +"%Y")
        DATE=$DATE_YEARED
    fi

    day_num=$(validate_day "$DATE") || exit 2
    month_num=$(validate_month "$DATE") || exit 2
    year_num=$(validate_year "$DATE") || exit 2

    days_in_month=(31 28 31 30 31 30 31 31 30 31 30 31)

    if is_leap_year "$year_num"; then
        days_in_month[1]=29
    fi

    day_num=$(validate_day "$DATE" "${days_in_month[month_num-1]}") || exit 2

    DAY=$day_num
    for ((i=0; i<month_num-1; i++)); do
        DAY=$((DAY + days_in_month[i]))
    done

    echo "got 2 argument. set time to $HOURS:$MINUTES and date to $DATE, day of the year: $DAY"
fi

