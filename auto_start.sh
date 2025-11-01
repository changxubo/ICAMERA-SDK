#!/bin/bash

# ICAMERA Demo Auto Start Script
# This script automatically starts the ICAMERA consumer mosaic demo

set -e  # Exit on any error

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging function
log() {
    echo -e "${BLUE}[$(date '+%Y-%m-%d %H:%M:%S')]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR $(date '+%Y-%m-%d %H:%M:%S')]${NC} $1" >&2
}

log_success() {
    echo -e "${GREEN}[SUCCESS $(date '+%Y-%m-%d %H:%M:%S')]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING $(date '+%Y-%m-%d %H:%M:%S')]${NC} $1"
}

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEMO_EXECUTABLE="${SCRIPT_DIR}/src/ConsumerMosaicDemo"
DEMO_SCRIPT="${SCRIPT_DIR}/src/ConsumerMosaicDemo.sh"

log "Starting ICAMERA Demo Auto Start Script"
log "Script directory: ${SCRIPT_DIR}"

# Function to check if running as root
check_root() {
    if [[ $EUID -eq 0 ]]; then
        log_warning "Running as root user"
        return 0
    else
        log "Running as non-root user"
        return 1
    fi
}

# Function to check USB devices
check_usb_devices() {
    log "Checking USB devices..."
    if command -v lsusb >/dev/null 2>&1; then
        lsusb
    else
        log_warning "lsusb command not found, skipping USB device check"
    fi
}

# Function to check required files
check_files() {
    log "Checking required files..."
    
    if [[ ! -f "${DEMO_SCRIPT}" ]]; then
        log_error "Demo script not found: ${DEMO_SCRIPT}"
        return 1
    fi
    
    if [[ ! -x "${DEMO_SCRIPT}" ]]; then
        log_warning "Demo script is not executable, attempting to fix permissions..."
        chmod +x "${DEMO_SCRIPT}" || {
            log_error "Failed to make script executable"
            return 1
        }
    fi
    
    if [[ ! -f "${DEMO_EXECUTABLE}" ]]; then
        log_error "Demo executable not found: ${DEMO_EXECUTABLE}"
        return 1
    fi
    
    if [[ ! -x "${DEMO_EXECUTABLE}" ]]; then
        log_warning "Demo executable is not executable, attempting to fix permissions..."
        chmod +x "${DEMO_EXECUTABLE}" || {
            log_error "Failed to make executable"
            return 1
        }
    fi
    
    log_success "All required files found and executable"
    return 0
}

# Function to check dependencies
check_dependencies() {
    log "Checking system dependencies..."
    
    local missing_deps=()
    
    # Check for required libraries (basic check)
    if ! ldconfig -p | grep -q "libQt5"; then
        missing_deps+=("Qt5 libraries")
    fi
    
    if ! ldconfig -p | grep -q "libxcb"; then
        missing_deps+=("XCB libraries")
    fi
    
    if [[ ${#missing_deps[@]} -gt 0 ]]; then
        log_warning "Some dependencies might be missing: ${missing_deps[*]}"
        log_warning "If the demo fails to start, please install dependencies as described in README.md"
    else
        log_success "Basic dependencies check passed"
    fi
}

# Function to start the demo
start_demo() {
    log "Changing to demo directory: ${SCRIPT_DIR}"
    cd "${SCRIPT_DIR}" || {
        log_error "Failed to change to demo directory"
        return 1
    }
    
    log "Starting ICAMERA Consumer Mosaic Demo..."
    
    # Check if we need sudo
    if check_root; then
        log "Running demo script directly (already root)"
        exec ./src/ConsumerMosaicDemo.sh "$@"
    else
        log "Running demo script with sudo"
        exec sudo ./src/ConsumerMosaicDemo.sh "$@"
    fi
}

# Function to handle cleanup on exit
cleanup() {
    local exit_code=$?
    if [[ $exit_code -eq 0 ]]; then
        log_success "Demo completed successfully"
    else
        log_error "Demo exited with error code: $exit_code"
    fi
}

# Set up signal handlers
trap cleanup EXIT
trap 'log_error "Script interrupted by user"; exit 130' INT TERM

# Main execution flow
main() {
    log "=== ICAMERA Demo Startup ==="
    
    # Check USB devices first
    check_usb_devices
    
    # Check if all required files exist and are executable
    if ! check_files; then
        log_error "File check failed, cannot continue"
        exit 1
    fi
    
    # Check basic system dependencies
    check_dependencies
    
    # Start the demo
    log "All checks passed, starting demo..."
    start_demo "$@"
}

# Run main function with all script arguments
main "$@"