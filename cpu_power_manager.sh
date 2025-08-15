#!/bin/bash

# CPU Power Manager - Automatically adjusts power limits based on battery status
# When battery is fully charged, allocates maximum power to CPU

# Configuration
NORMAL_POWER_LIMIT=115000000  # 115W (current setting)
MAX_POWER_LIMIT=150000000     # 150W (when not charging)
ULTRA_POWER_LIMIT=180000000   # 180W (experimental max)

# Power limit files
PL1_FILE="/sys/class/powercap/intel-rapl:0/constraint_0_power_limit_uw"
PL2_FILE="/sys/class/powercap/intel-rapl:0/constraint_1_power_limit_uw"

# Battery status files
BATTERY_STATUS="/sys/class/power_supply/BAT0/status"
BATTERY_CAPACITY="/sys/class/power_supply/BAT0/capacity"
AC_ONLINE="/sys/class/power_supply/AC0/online"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to set power limits
set_power_limit() {
    local limit=$1
    local mode=$2
    
    echo $limit | sudo tee $PL1_FILE > /dev/null
    echo $limit | sudo tee $PL2_FILE > /dev/null
    
    printf "${GREEN}[$(date '+%H:%M:%S')]${NC} Power limit set to ${BLUE}$((limit/1000000))W${NC} - ${YELLOW}$mode${NC}\n"
}

# Function to get current status
get_status() {
    local ac_status=$(cat $AC_ONLINE)
    local battery_status=$(cat $BATTERY_STATUS)
    local battery_capacity=$(cat $BATTERY_CAPACITY)
    local current_limit=$(cat $PL1_FILE)
    
    printf "${BLUE}=== CPU Power Manager Status ===${NC}\n"
    printf "AC Adapter: %s\n" $([ "$ac_status" = "1" ] && echo "${GREEN}Connected${NC}" || echo "${RED}Disconnected${NC}")
    printf "Battery: ${YELLOW}%s${NC} at ${BLUE}%s%%${NC}\n" "$battery_status" "$battery_capacity"
    printf "Current Power Limit: ${BLUE}$((current_limit/1000000))W${NC}\n"
    printf "CPU Temperature: ${BLUE}$(sensors | grep 'Package id 0' | awk '{print $4}')${NC}\n"
    echo
}

# Function to monitor and adjust power
monitor_power() {
    printf "${GREEN}Starting CPU Power Manager...${NC}\n"
    printf "${YELLOW}Press Ctrl+C to stop${NC}\n\n"
    
    while true; do
        local ac_status=$(cat $AC_ONLINE)
        local battery_status=$(cat $BATTERY_STATUS)
        local battery_capacity=$(cat $BATTERY_CAPACITY)
        local temp=$(sensors | grep 'Package id 0' | awk '{print $4}' | sed 's/[+°C]//g')
        
        # Check if AC is connected
        if [ "$ac_status" = "0" ]; then
            # On battery - use conservative power
            set_power_limit 45000000 "BATTERY MODE (45W)"
        elif [ "$battery_status" = "Full" ] || [ "$battery_capacity" -ge 95 ]; then
            # Battery full - maximum power to CPU
            if [ "${temp%.*}" -lt 75 ]; then
                set_power_limit $ULTRA_POWER_LIMIT "ULTRA MODE (180W) - Battery Full"
            else
                set_power_limit $MAX_POWER_LIMIT "HIGH MODE (150W) - Battery Full, Temp Warning"
            fi
        elif [ "$battery_status" = "Charging" ]; then
            # Charging - balanced power
            set_power_limit $NORMAL_POWER_LIMIT "NORMAL MODE (115W) - Charging"
        else
            # Default case
            set_power_limit $NORMAL_POWER_LIMIT "NORMAL MODE (115W) - Default"
        fi
        
        # Show current status
        get_status
        
        sleep 30  # Check every 30 seconds
    done
}

# Function to set specific mode
set_mode() {
    case $1 in
        "battery"|"eco")
            set_power_limit 45000000 "ECO MODE (45W)"
            ;;
        "normal"|"balanced")
            set_power_limit $NORMAL_POWER_LIMIT "NORMAL MODE (115W)"
            ;;
        "high"|"performance")
            set_power_limit $MAX_POWER_LIMIT "HIGH PERFORMANCE (150W)"
            ;;
        "ultra"|"max")
            set_power_limit $ULTRA_POWER_LIMIT "ULTRA PERFORMANCE (180W)"
            ;;
        *)
            printf "${RED}Invalid mode. Use: battery|normal|high|ultra${NC}\n"
            exit 1
            ;;
    esac
}

# Main script logic
case ${1:-monitor} in
    "monitor"|"auto")
        monitor_power
        ;;
    "status")
        get_status
        ;;
    "battery"|"normal"|"high"|"ultra"|"eco"|"balanced"|"performance"|"max")
        set_mode $1
        get_status
        ;;
    "help"|"--help"|"-h")
        printf "${BLUE}CPU Power Manager${NC}\n\n"
        printf "${YELLOW}Usage:${NC}\n"
        printf "  $0 [mode]\n\n"
        printf "${YELLOW}Modes:${NC}\n"
        printf "  ${GREEN}monitor${NC}    - Auto-adjust based on battery status (default)\n"
        printf "  ${GREEN}status${NC}     - Show current status\n"
        printf "  ${GREEN}battery${NC}    - Eco mode (45W) - for battery use\n"
        printf "  ${GREEN}normal${NC}     - Normal mode (115W) - balanced\n"
        printf "  ${GREEN}high${NC}       - High performance (150W)\n"
        printf "  ${GREEN}ultra${NC}      - Ultra performance (180W) - when battery full\n"
        printf "  ${GREEN}help${NC}       - Show this help\n\n"
        printf "${YELLOW}Examples:${NC}\n"
        printf "  $0                    # Start auto-monitoring\n"
        printf "  $0 status            # Check current status\n"
        printf "  $0 ultra             # Set to ultra mode manually\n"
        ;;
    *)
        printf "${RED}Unknown command: $1${NC}\n"
        printf "Use '$0 help' for usage information\n"
        exit 1
        ;;
esac
