#!/bin/zsh
# Author: Robert Henderson
# Date: 09-02-2026
#
# Description:
#   Template script with reusable logging function.
#   Copy this file as a starting point for new scripts.
#
# Goals:
#   - Provide consistent logging with timestamps and severity levels
#   - Support output to both terminal and log file
#

## Variables ##

# Log file path (set to empty string to disable file logging)
# Can be overridden via environment variable or command line
LOG_FILE="${LOG_FILE:-}"

## Functions ##

# log <level> <message>
#   Writes a timestamped message to stdout and optionally to a log file.
#   Supported levels: INFO, WARN, ERROR, SUCCESS
#   Colors are applied to terminal output; plain text is written to log file.
#
#   Usage:
#     log INFO  "Starting process"
#     log WARN  "This is a warning"
#     log ERROR "Something failed"
#     log SUCCESS "Done"
log() {
    local level="${1}"
    local message="${2}"
    local timestamp
    timestamp=$(date "+%Y-%m-%d %H:%M:%S")

    # Define colors for terminal output
    local color_reset="\033[0m"
    local color_info="\033[0;34m"      # Blue
    local color_warn="\033[0;33m"      # Yellow
    local color_error="\033[0;31m"     # Red
    local color_success="\033[0;32m"   # Green

    local color=""
    case "${level}" in
        INFO)    color="${color_info}" ;;
        WARN)    color="${color_warn}" ;;
        ERROR)   color="${color_error}" ;;
        SUCCESS) color="${color_success}" ;;
        *)       color="${color_reset}" ;;
    esac

    # Format the log line
    local formatted="[${timestamp}] [${level}] ${message}"

    # Output to terminal with color
    echo -e "${color}${formatted}${color_reset}"

    # Output to log file (plain text, no colors)
    if [[ -n "${LOG_FILE}" ]]; then
        echo "${formatted}" >> "${LOG_FILE}"
    fi
}

## Example Usage ##

log INFO  "Script started"
log WARN  "This is a warning message"
log ERROR "This is an error message"
log SUCCESS "Script completed successfully"

exit 0
