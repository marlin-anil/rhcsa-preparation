# rhcsa-preparation EXAM RHEL10

### Prerequisted :
- 2 server
- OS rhel 10

### Following this scenario
#### referense from : http://10.20.10.251:8001/courses/rhcsa

#### For network configuration i prefer to use nmtui (NetworkManager UI) to set set network configuration
```
# user user root for administartor access, or u can use sudo for privillage access
sudo nmtui
# restart and apply
sudo systemctl restart NetworkManager
```


#### Create hostname server1.example.com & server2.example.com
```
# run this command to each server
hostnamectl set-hostname server1.example.com
hostnamectl set-hostname server2.example.com
```

#### Create user administrative with name anna
- On both server
```
# running this follow command with root user
useradd anna
# wheel is a Administrator gorup in rhel or linux
usermod -aG wheel anna
# for verify, use the following command 
sudo whoami
```

### Makesere both server can resolution 
- On both server
```
# Add entries each server in file configuration /etc/host, use root user for editting file configuration or u can use sudo vi /etc/hosts
10.100.36.61  server1.example.com  server1
10.100.36.62  server2.example.com  server1
```

### remove the root password with change password on boot menu
- On server 1
```
# Follwing this command for reboot
sudo reboot
# U can press "arrow" for disturb prosessing start and enter to edit grub with press "e"
# Add init=/bin/bash after line and then press ctrl + x
# mount root file system, with access rw
mount -o remount rw, /
# Change the password
passwd
# create file /.autorelabel
touch /.autorelabel
# for restart
exec /usr/lib/systemd/systemd
```

### Configuring repositories access
- On server 1
```
# Create ISO file /rhel10.iso based on the installation dvd, withh dd command for convert and copy
dd if=/dev/sr0 of=/rhel10.iso bs=1M
# Create Repo Directory
mkdir repo
# Add entries on fstab file configuration
/rhel10.iso    /repo    iso9660      defaults    00
# mounting the configuration
mount -a

# Install httpd for webserver
dnf install -y httpd
# Replace the entries /var/www/html with /repo in /etc/httpd/conf/httpd.conf
# For change the content, we can also access content from /repo to other server 
configuration file
DocumentRoot "/repo"
<Directory "/repo">
    AllowOverride None
    # Allow open access:
    Require all granted
</Directory>
# Add setting security access for all content in /repo for webserver with semanage
 semanage fcontext -a -t httpd_sys_content_t "/repo(/.*)?"
# for applying fcontex rule set
restorecon -Rv /repo
# Allow port firewall for service http presistenly
firewall-cmd --add-service http
firewall-cmd --add-service http --permanent
# Also enable and check the status httpd service
systemctl enable --now httpd
systemctl status httpd
```

- On Both server
```
# Configure repo /etc/yum.repos.d/BaseOS.repo for package manager repository BaseOS
# We use url from web server on server 1 from reachout /repo/BaseOS
[BaseOS]
name=Base0S
baseurl=http://server1.example.com/BaseOS 
gpgcheck=0

# Configure repo /etc/yum.repos.d/BaseOS.repo for package manager repository BaseOS
# We use url from web server on server 1 from reachout /repo/AppStream
[AppStream]
name=AppStream
baseurl=http://server1.example.com/AppStream
gpgcheck=0

# Try to install other package service like nmap (network mapper)
# Must be success, to validate the configuration all process about create directory /repo mount, webserver and repo file configuration is right 
sudo dnf install -y nmap
```

### Managing Disk
```
# For showing blok device on the system
lsblk
# Initialized add partition
fdisk /dev/sda
# add partition with follow this, press n (new) enter after last sector create 1G or ur recomendation and add one partition again and the and press t for type u can also add swap (virtual memory temporary), after all u can press p for print partition table, and exit and save with w for write table partition
# notes fuser -m /dev/sda for showing processing user on /dev/sda and lsof for list open file, wipefs for removing signature from target partition
# Create file system with type ext4
mkfs.ext4 /dev/sda1
# Create swap space (mudahnya ini memori virtual cadangan)
mkswap /dev/sda2
# For showng blockdata id / metadata from block
blkid
# An efficient way to get the UUID of the /dev/sda1 partition for system configuration purposes.
blkid | awk 'sda1 { print $2 }'
# Entering result UUID from commad blkid to /etc/fstab
blkid | awk '/sda1/ { print $2 }' >> /etc/fstab
blkid | awk '/sda2/ { print $2 }' >> /etc/fstab
# Add entries like this following on /etc/fstab file configuration
UUID="25d4f2f3-f3ef-4439-9cf7-97a2ddb74298"     /mnt/files      ext4    defaults        00
UUID="3d91e82e-1ca7-4643-837e-97de9d25f4a7"     none            swap    defaults        00
# For activing all swap space
swapon -a
# For Checking use of memory on type megabytes
free -m
```

### Create lvm and rezise
```
# Create LVM with name myfiles uses 8MiB extents

# Configure use 75 extents
# Format t with xfs filesystem and ensure it mounts persistently on /mnt/data
# Increase the size of the /logical volume by 5GiB
# Create volume group

```






