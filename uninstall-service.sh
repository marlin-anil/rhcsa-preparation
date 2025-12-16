#!/bin/bash
# Script to uninstall NFS, Autofs, HTTPD, and Chronyd

# Define services
SERVICES=("nfs-server" "autofs" "httpd" "chronyd")

echo "Stopping and disabling services..."
for svc in "${SERVICES[@]}"; do
    systemctl stop $svc 2>/dev/null
    systemctl disable $svc 2>/dev/null
done

echo "Removing packages..."
dnf remove -y nfs-utils autofs httpd chrony

echo "Cleaning up unused dependencies..."
dnf autoremove -y

echo "Verifying removal..."
for pkg in nfs-utils autofs httpd chrony; do
    rpm -q $pkg || echo "$pkg successfully removed."
done

echo "All selected services have been uninstalled."
