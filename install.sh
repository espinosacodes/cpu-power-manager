#!/bin/bash

# CPU Power Manager Installation Script
# Installs dependencies, sets up permissions, and optionally enables systemd service

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Print functions
print_info() { printf "${BLUE}[INFO]${NC} $1\n"; }
print_success() { printf "${GREEN}[SUCCESS]${NC} $1\n"; }
print_warning() { printf "${YELLOW}[WARNING]${NC} $1\n"; }
print_error() { printf "${RED}[ERROR]${NC} $1\n"; }

# Check if running as root
check_not_root() {
    if [ "$EUID" -eq 0 ]; then
        print_error "Don't run this script as root! Run as regular user."
        exit 1
    fi
}

# Detect Linux distribution
detect_distro() {
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        DISTRO=$ID
    else
        print_error "Cannot detect Linux distribution"
        exit 1
    fi
    print_info "Detected distribution: $DISTRO"
}

# Install dependencies based on distribution
install_dependencies() {
    print_info "Installing dependencies..."
    
    case $DISTRO in
        "arch"|"manjaro")
            sudo pacman -S --needed lm_sensors
            ;;
        "ubuntu"|"debian"|"pop"|"elementary")
            sudo apt update
            sudo apt install -y lm-sensors
            ;;
        "fedora"|"rhel"|"centos")
            sudo dnf install -y lm_sensors
            ;;
        "opensuse"|"suse")
            sudo zypper install -y sensors
            ;;
        *)
            print_warning "Unknown distribution. Please install 'lm-sensors' manually."
            read -p "Press Enter to continue..."
            ;;
    esac
    
    print_success "Dependencies installed"
}

# Check for Intel CPU with RAPL support
check_intel_rapl() {
    print_info "Checking for Intel CPU with RAPL support..."
    
    if ! grep -q "GenuineIntel" /proc/cpuinfo; then
        print_error "This tool requires an Intel CPU"
        exit 1
    fi
    
    if [ ! -d "/sys/class/powercap/intel-rapl:0" ]; then
        print_error "Intel RAPL not available. Your CPU may not support power capping."
        print_info "Try loading the intel_rapl module: sudo modprobe intel_rapl"
        exit 1
    fi
    
    print_success "Intel RAPL support detected"
}

# Setup permissions
setup_permissions() {
    print_info "Setting up permissions..."
    
    # Make script executable
    chmod +x cpu_power_manager.sh
    
    # Add user to necessary groups if they exist
    if getent group power > /dev/null 2>&1; then
        sudo usermod -a -G power $USER
        print_info "Added user to 'power' group"
    fi
    
    print_success "Permissions configured"
}

# Test installation
test_installation() {
    print_info "Testing installation..."
    
    if ./cpu_power_manager.sh status > /dev/null 2>&1; then
        print_success "Installation test passed"
    else
        print_error "Installation test failed. Check permissions and dependencies."
        exit 1
    fi
}

# Install systemd service
install_service() {
    print_info "Installing systemd service..."
    
    # Update service file with correct path
    sed "s|/home/santiago/cpu_power_manager.sh|$(pwd)/cpu_power_manager.sh|g" \
        cpu-power-manager.service > /tmp/cpu-power-manager.service
    
    sed -i "s|User=santiago|User=$USER|g" /tmp/cpu-power-manager.service
    
    # Copy to systemd directory
    mkdir -p ~/.config/systemd/user/
    cp /tmp/cpu-power-manager.service ~/.config/systemd/user/
    
    # Reload systemd and enable service
    systemctl --user daemon-reload
    
    print_success "Systemd service installed"
    print_info "To enable auto-start: systemctl --user enable cpu-power-manager.service"
    print_info "To start now: systemctl --user start cpu-power-manager.service"
}

# Main installation function
main() {
    printf "${BLUE}"
    cat << "EOF"
    ______ ____  __  __   ____                          __  ___                                 
   / ____// __ \/ / / /  / __ \____ _      _____  _____/  |/  /___ _____  ____ _____ ____  _____
  / /    / /_/ / / / /  / /_/ / __ \ | /| / / _ \/ ___/ /|_/ / __ `/ __ \/ __ `/ __ `/ _ \/ ___/
 / /___ / ____/ /_/ /  / ____/ /_/ / |/ |/ /  __/ /  / /  / / /_/ / / / / /_/ / /_/ /  __/ /    
 \____//_/    \____/  /_/    \____/|__/|__/\___/_/  /_/  /_/\__,_/_/ /_/\__,_/\__, /\___/_/     
                                                                             /____/              
EOF
    printf "${NC}\n"
    
    print_info "Starting CPU Power Manager installation..."
    
    # Run installation steps
    check_not_root
    detect_distro
    install_dependencies
    check_intel_rapl
    setup_permissions
    test_installation
    
    # Ask about systemd service
    echo
    read -p "$(printf "${YELLOW}Install systemd service for auto-start? [y/N]: ${NC}")" -r
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        install_service
    fi
    
    # Installation complete
    echo
    print_success "Installation completed successfully!"
    echo
    printf "${GREEN}Next steps:${NC}\n"
    printf "  1. Test: ${BLUE}./cpu_power_manager.sh status${NC}\n"
    printf "  2. Run: ${BLUE}./cpu_power_manager.sh monitor${NC}\n"
    printf "  3. Help: ${BLUE}./cpu_power_manager.sh help${NC}\n"
    echo
    printf "${YELLOW}Note: You may need to log out and back in for group changes to take effect${NC}\n"
}

# Run main function
main "$@"
