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

## Case
Makesure u can change the password of the root user on boot menu, for entering the server 2

### remove the root password with change password on boot menu, try on server 2 
```
# Follwing this command for reboot
sudo reboot
# U can press "arrow" for disturb prosessing start and enter to edit grub with press "e"
# Add init=/bin/bash after line and then press ctrl + x
# Mount root file system, with access rw
mount -o remount rw, /
# Change the password
passwd
# Create file /.autorelabel
touch /.autorelabel
# for restart
exec /usr/lib/systemd/systemd
```

## Case


### Configuring repositories access from server 1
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

## Case 

### Managing Disk, running on root user
```
# For showing blok device on the system
lsblk
# The partition have to type, MBR and GPT, use m for help to showing the code of type, 'g' for GPT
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
UUID=25d4f2f3-f3ef-4439-9cf7-97a2ddb74298     /mnt/files      ext4    defaults        00
UUID=3d91e82e-1ca7-4643-837e-97de9d25f4a7     none            swap    defaults        00
# For activing all swap space
swapon -a
# For Checking use of memory on type megabytes
free -m
```

## Case
Create logical volume with the name myfiles. Ensure it uses 8MiB extents, configure the volume to use 75 extents, format with the xfs filesystem and ensure it mounts persistenly on /mnt/data, increase the size of the logical volume by 5 GiB, and also create a volume group. 
Okay breakdown lina, i will tell u about structure storage is like this,
Physical Volume -> Volume Group -> Logical Volume

### Create lvm and rezise on server1
```
# Create volume group, by default extend is 4Mib
vgcreate vg_data /dev/sdb3
# if u want to remove volume group
vgremove vg_data
# create volume group with extent 8Mib
vgcreate -s 8Mib vg_data /dev/sdb3
# Configure use 75 extents
lvcreate -n myfiles -l 75 vg_data
# Create directory for mounting
mkdir /mnt/data
# Create filesystem with format xfs
mkfs.xfs /dev/vg_data/myfiles
# For the presisten mounting setting on /etc/fstab
/dev/vg_data/myfiles                /mnt/data    xfs    defaults    0 0
# Increase the size of the /logical volume by 500 M, the first type we can show the vg who dont have space, in this example i use 'root'
vgs
# Use vgextend for add free space, use the free partition
vgextend root /dev/sdb1
# Extend logical volume /dev/rhel/root the explanation of option -r for rezise -L for extend
lvextend rhel -r -L +500M /dev/rhel/root
# For the format xfs cant be reduce, i hope the exam didnt have thetask of reduce
# DONT FORGET TO REBOOT
reboot
```

## Case 
Create share group directory /data/sales and ensure that chisha is the owner of that directory, owner and gorup sales can have to the access, read and write files in it. Other user should have no permission at all, and any new file that is created in this directory is group-owned by the group sales automatically, and can only be deleted by chisha, as well as the user created the file  

### Managing user groups and Managing permission files try on server 2
```
# Create secondary group (this not a default gorup by user, we can create or custom) and  create user
groupadd sales
useradd ria
# Create user with uid, optionally i just in the mood to try use uid
useradd -u 1234 chisha
# If u want to create a user who ant have access or open interactive shell, example name user is "myapps"
useradd -s /usr/sbin/nologin myapps
# If u want to change the mode of user login access, example the username is sasa
usermod --shell /usr/sbin/nologin sasa
# the way try to verify that is cannt access login
sudo su - myapps
# --> the output This account is currently not available.
# For showing the user we was created
cat /etc/passwd
# Create a directory from the user root, we use opti -p that's the meaning of parent, so we can create a directory and subdirectory at the onetime
mkdir -p /data/sales
# Change the owner and the group owner of the directory
chown chisha:sales /data/sales
# Running thats the following command to make a permission like in the case above
# First entering the directory data
cd data
# After that we can run this folllowing command to give permission
# Okay, i will tell about meaning of 3770, 3 is 2+1 for set permission thats the file with in the subdirectory just can be deleted by the owner file (1) and new file that is created in this directory is group-owned by the group sales automatically (2), and then the 7 is sum for all access ( 4 read, 2 write and 1 for execute) for the owner and the group, 0 for non access to other, the structure (owner,group,other)
chmod 3770 sales
```

## Case


### Scheduling Job
Shcedule a systemd timer job that writes "hello folks" to syslog every Monday through Friday at 2 AM. Make sure this job is executed as the user chisha
```
# Use command loginctl for let a user keep running background services or processes even after logging out of the system
loginctl enable-linger chisha
# creates a directory in your home folder that systemd uses to store your user-level service (hint: individual) and timer units
mkdir .config/systemd/user
# Create .service files → define what to run, i use example hello.service
vi hello.service
[Unit]
Description=Shcedule job for write hello works

[Service]
Type=oneshot
ExecStart=/usr/bin/logger "hello folks"

# Create .timer files → define when to run,  i use example hello.timer
Vi hello.timer
[Unit]
Description=This time source

[Timer]
OnCalendar=Mon..Fri *-*-* 02:00:00
Persistent=true
Unit=hello.service

[Install]
WantedBy=default.target

```

##  Case 9
On serevr2, add the flatpak repository https://dl.flathub.flatpakrepo in such a away that it is accessible for user chisha only
As user chisha, install the gimp application form this repository, in such a way that it is accessible for this user only

### Managing Flatpak
```
# login to user chisha
ssh chisha@locahost
# Add repository form source flathub, 
flatpak remote-add --if-not-exists --user flathub https://dl.flathub.org/repo/flathub.flatpakrepo
# For showing the remote we add before
flatpak remotes --show-details
# Install the gimp application for user chisa only
flatpak install --user gimp
```


## Case 14
On server2, finding all files in the /usr directory that have either the SUID or the SGID permission set and a size smaller than 100KiB
Copy these files to /root/sugidfiles

### Finding files
```
# Create a directory
mkdir /root/sugidfiles
# Find the file who have SUID Permission an size smaller than 100Kib
find /usr -perm /4000 -size -100k
# Find the file who have SGID Permission an size smaller than 100Kib
find /usr -perm /6000 -size -100k
# Copy these files to /root/sugidfiles
find /usr -perm /4000 -size -100k -exec cp {} /root/sugidfiles/ \;
find /usr -perm /6000 -size -100k -exec cp {} /root/sugidfiles/ \;
```

## Case 15
On server2, find all files in the /etc directory and its subdirectories that contain the text "Administrator" or "administrator"
Write the names of these files, as well as the lines with the matching text to the file /root/administratorfiles.txt

### Finding Patterns in Files
```
# For finding the files with name Administrator and administrator in drectory /etc, use * for showing all like the pattern
grep -R '[Aa]dministrator' /etc/*
# Write the names of these files in /root/administratorfiles.txt
grep -R '[Aa]dministrator' /etc/* > /root/administratorfiles.txt
```




