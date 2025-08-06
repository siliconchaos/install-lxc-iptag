#!/usr/bin/env -S bash

#
# lxc-iptag Management Script
# ===========================
#
# Description: Convenience management wrapper for the lxc-iptag project that automatically
#              adds IP address tags to Proxmox LXC containers, making them visible in the
#              Proxmox VE web interface.
#
# Purpose: This script provides a unified interface to install, update, uninstall, and
#          manage the lxc-iptag service without having to remember different commands
#          or download scripts manually.
#
# Features:
#   - Install lxc-iptag using the official installer
#   - Update to latest version from GitHub
#   - Uninstall with options to preserve or remove IP tags
#   - Check service status and view logs
#   - Edit configuration with automatic service restart option
#   - Comprehensive status reporting
#
# Requirements:
#   - Proxmox VE environment with LXC containers
#   - Root or sudo access
#   - Internet connection for downloading components
#   - curl (for downloading scripts and updates)
#
# Target Project: https://github.com/gitsang/lxc-iptag
# Author: Robert Wallace
# License: See LICENSE file
#
# Usage: ./install-lxc-iptag.sh {install|update|uninstall|status|config|edit|logs}
#

set -e

INSTALL_DIR="/usr/local/bin"
CONF_DIR="/usr/local/etc"
SERVICE_FILE="/etc/systemd/system/lxc-iptag.service"
INSTALL_SCRIPT_URL="https://raw.githubusercontent.com/gitsang/lxc-iptag/main/install.sh"
UPDATE_SCRIPT_URL="https://raw.githubusercontent.com/gitsang/lxc-iptag/main/lxc-iptag"
UNINSTALL_SCRIPT_URL="https://raw.githubusercontent.com/gitsang/lxc-iptag/main/uninstall.sh"
CONFIG_FILE="$CONF_DIR/lxc-iptag.conf"

install() {
  echo "Installing lxc-iptag using official installer..."
  echo ""
  
  # Check if running as root or with sudo
  if [[ $EUID -ne 0 ]]; then
    echo "This script must be run as root or with sudo"
    echo "Try: sudo $0 install"
    exit 1
  fi
  
  # Download and run the official installer
  echo "Downloading and running official installer..."
  curl -sL "$INSTALL_SCRIPT_URL" | bash
  
  echo ""
  echo "lxc-iptag installation completed successfully!"
  echo ""
  echo "Files installed:"
  echo " - Script: $INSTALL_DIR/lxc-iptag"
  echo " - Config: $CONFIG_FILE"
  echo " - Service: $SERVICE_FILE"
  echo ""
  echo "🔧 Service status:"
  systemctl status lxc-iptag.service --no-pager -l
  echo ""
  echo "Default CIDR configuration includes:"
  echo " - 192.168.0.0/16 (Private Class C)"
  echo " - 172.16.0.0/12 (Private Class B)"  
  echo " - 10.0.0.0/8 (Private Class A)"
  echo " - 100.64.0.0/10 (CGNAT - includes Tailscale)"
  echo ""
  echo "Useful commands:"
  echo " - View logs: journalctl -u lxc-iptag.service -f"
  echo " - Edit config: $0 edit"
  echo " - Check status: $0 status"
}

update() {
  echo "Updating lxc-iptag..."
  
  # Check if installed
  if [[ ! -f "$INSTALL_DIR/lxc-iptag" ]]; then
    echo "lxc-iptag is not installed. Run '$0 install' first."
    exit 1
  fi
  
  # Use the official update commands from README
  echo "Downloading latest version..."
  curl -sSL "$UPDATE_SCRIPT_URL" -o "$INSTALL_DIR/lxc-iptag" && chmod +x "$INSTALL_DIR/lxc-iptag"
  
  echo "Restarting service..."
  systemctl restart lxc-iptag.service
  
  echo "lxc-iptag updated successfully!"
  echo ""
  systemctl status lxc-iptag.service --no-pager -l
}

uninstall() {
  echo "lxc-iptag Uninstall Options:"
  echo ""
  echo "1) Basic uninstall (stops service, removes files, keeps existing IP tags)"
  echo "2) Complete uninstall (removes everything including all IP tags from containers)"
  echo ""
  echo -n "Enter choice (1 or 2): "
  read -r choice
  
  case $choice in
    1)
      echo ""
      echo "Performing basic uninstall..."
      # Basic uninstall commands from README
      systemctl stop lxc-iptag.service || true
      systemctl disable lxc-iptag.service || true
      rm -f "$SERVICE_FILE"
      rm -f "$CONFIG_FILE"
      rm -f "$INSTALL_DIR/lxc-iptag"
      systemctl daemon-reload
      echo "lxc-iptag uninstalled (IP tags preserved on containers)"
      ;;
    2)
      echo ""
      echo "Performing complete uninstall (removing all IP tags from containers)..."
      echo "This will remove ALL IP tags from ALL containers!"
      echo -n "Are you sure? (type 'yes' to confirm): "
      read -r confirm
      if [[ $confirm == "yes" ]]; then
        # Complete uninstall using official script
        curl -sL "$UNINSTALL_SCRIPT_URL" | bash
        echo "lxc-iptag and all IP tags removed completely"
      else
        echo "Uninstall cancelled"
        exit 1
      fi
      ;;
    *)
      echo "Invalid choice. Exiting."
      exit 1
      ;;
  esac
}

status() {
  echo "lxc-iptag Status Check:"
  echo "======================="
  
  # Check if files exist
  echo ""
  echo "Installation Files:"
  if [[ -f "$INSTALL_DIR/lxc-iptag" ]]; then
    echo "  Script: $INSTALL_DIR/lxc-iptag"
  else
    echo "  Script: $INSTALL_DIR/lxc-iptag (not found)"
  fi
  
  if [[ -f "$CONFIG_FILE" ]]; then
    echo "  Config: $CONFIG_FILE"
  else
    echo "  Config: $CONFIG_FILE (not found)"
  fi
  
  if [[ -f "$SERVICE_FILE" ]]; then
    echo "  Service: $SERVICE_FILE"
  else
    echo "  Service: $SERVICE_FILE (not found)"
  fi
  
  echo ""
  echo "Service Status:"
  if systemctl is-active --quiet lxc-iptag.service 2>/dev/null; then
    echo "  Service is running"
  else
    echo "  Service is not running"
  fi
  
  if systemctl is-enabled --quiet lxc-iptag.service 2>/dev/null; then
    echo "  Service is enabled (starts on boot)"
  else
    echo "  Service is not enabled"
  fi
  
  echo ""
  echo "Detailed Service Status:"
  systemctl status lxc-iptag.service --no-pager -l 2>/dev/null || echo "  Service not found"
  
  echo ""
  echo "Recent Logs (last 5 lines):"
  journalctl -u lxc-iptag.service -n 5 --no-pager 2>/dev/null || echo "  No logs available"
}

show_config() {
  echo "Current Configuration:"
  echo "======================"
  if [[ -f "$CONFIG_FILE" ]]; then
    cat "$CONFIG_FILE"
  else
    echo "Configuration file not found: $CONFIG_FILE"
    echo "Run '$0 install' first"
  fi
}

edit_config() {
  if [[ ! -f "$CONFIG_FILE" ]]; then
    echo "Configuration file not found: $CONFIG_FILE"
    echo "Run '$0 install' first"
    exit 1
  fi
  
  echo "Opening configuration file for editing..."
  echo "File: $CONFIG_FILE"
  echo ""
  
  # Use the user's preferred editor
  ${EDITOR:-nano} "$CONFIG_FILE"
  
  echo ""
  echo "Configuration updated. Restart service to apply changes? (y/N)"
  read -r restart
  if [[ $restart =~ ^[Yy]$ ]]; then
    systemctl restart lxc-iptag.service
    echo "Service restarted successfully"
    echo ""
    systemctl status lxc-iptag.service --no-pager -l
  else
    echo "Remember to restart the service later: systemctl restart lxc-iptag.service"
  fi
}

logs() {
  echo "lxc-iptag Service Logs (Press Ctrl+C to exit):"
  echo "=============================================="
  echo ""
  journalctl -u lxc-iptag.service -f
}

usage() {
  cat << 'USAGE'
lxc-iptag Management Script
===========================

This script manages the lxc-iptag service that automatically adds IP address
tags to Proxmox LXC containers, making them visible in the web interface.

Usage: ./install-lxc-iptag.sh {install|update|uninstall|status|config|edit|logs}

Commands:
  install    - Install lxc-iptag using the official installer
  update     - Update lxc-iptag script to the latest version  
  uninstall  - Remove lxc-iptag (with options for keeping/removing IP tags)
  status     - Show detailed installation and service status
  config     - Display current configuration file
  edit       - Edit configuration file and optionally restart service
  logs       - Follow service logs in real-time

Default CIDR Configuration:
  • 192.168.0.0/16 (Private Class C networks)
  • 172.16.0.0/12  (Private Class B networks) 
  • 10.0.0.0/8     (Private Class A networks)
  • 100.64.0.0/10  (CGNAT range - includes Tailscale, Netbird, etc.)

Project: https://github.com/gitsang/lxc-iptag
Requirements: Proxmox VE with LXC containers
Prerequisites: ipcalc (installed automatically)

USAGE
}

# Main script logic
case "$1" in
  install)
    install
    ;;
  update)
    update
    ;;
  uninstall)
    uninstall
    ;;
  status)
    status
    ;;
  config)
    show_config
    ;;
  edit)
    edit_config
    ;;
  logs)
    logs
    ;;
  *)
    usage
    exit 1
    ;;
esac
