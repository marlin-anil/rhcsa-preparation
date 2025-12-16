# rhcsa-preparation EXAM RHEL10

### Prerequisted :
- 2 server
- OS rhel 10

### Following this scenario
#### Reference from : http://10.20.10.251:8001/courses/rhcsa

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

## Case 1 - 3
On server1, Create an ISO file with the name /rhel10.iso based on the installation DVD, Mount this ISO file persistenly on the directory /repo and provide to this access to this directory contents using the apache web server (httpd), such can be used as a repository.

Di server 1 buat file iso dengan nama /rhel20.iso dengan based instalasi dari DVD (Pastikan DVD connect dengan server) disini kita menggunakan commend dd untuk concert dan copy dari DVD(sr0), agar permanen kita mount dengan nama direktori /repo, dan akan kita akses sebagai repositori bersama untuk server2 juga, lewat web server apache (disini maksudnya httpd) 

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

## Case 4
On server1, use your virtualization software to increase the size of your primary disk in such a way that at least 10GIB of unallocated disk space is available.
In the free disk space , create 1GiB partition and format it with the ext file system. Make sure is mounted persistenly its UUID on the /mnt/files directory
Also create a 1 GiB swap partition and ensure it iis mounted persistenly using its UUID.

Di server satu kita tambahakn disk dengan besar 10GiB untuk available kita buat partisi, kita buat 2 partisi satu untuk filesystem dengan besar 1GB agar permanent kita mounting di direktori /mnt/files, kita juga membuat partisi swap untuk free space dengan besar 1GiB, keduanya kita mounting dengan UUID.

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

## Case 5
Create logical volume with the name myfiles. Ensure it uses 8MiB extents, configure the volume to use 75 extents, format with the xfs filesystem and ensure it mounts persistenly on /mnt/data, increase the size of the logical volume by 5 GiB, and also create a volume group. 

Buat logical volume dengan nama myfiles, pastikan menggunakan extents 8MiB (ini kita atur di volume group) untuk logical volume kita extent ke angka 75, kita format dengan tipe xfs filesyetem dan harus mounting secara permanent di direktori /mnt/data, task juga meminta kita untuk meningkatkan logical volume sebesar 5GB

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
# Increase the size of the /logical volume by 5G, the first type we can show the vg who dont have space, in this example i use 'root'
vgs
# Use vgextend for add free space, use the free partition
vgextend root /dev/sdb1
# Extend logical volume /dev/rhel/root the explanation of option -r for rezise -L for extend
lvextend rhel -r -L +5G /dev/rhel/root
# For the format xfs cant be reduce, i hope the exam didnt have thetask of reduce
# DONT FORGET TO REBOOT
reboot
# After that we can verifying with
lsblk
df -Th
```

## Case 6 - 7
Create user chisha with 1234 UID, make a chisa as member of group sales, also create user who dont have access login with name my apss

Create share group directory /data/sales and ensure that chisha is the owner of that directory, owner and gorup sales can have to the access, read and write files in it. Other user should have no permission at all, and any new file that is created in this directory is group-owned by the group sales automatically, and can only be deleted by chisha, as well as the user created the file  

Buat user chisa dengan set uid 1234, kita perlu membuat group dengan nama sales dan masukan chisha dalam group tersebut, selain itu buat user dengan nama myapps yang tidak memiliki akses untuk login ke interaktif shell.

Buat sharing group direktori /data/sales dan pastikan kita set chisha sebagai ownernya, owner dan member group bisa akses file di direktori ini, untuk user lain tidak memiliki permission sama sekali, dan pastikan file atau subdirectry yang dibuat akan dimiliki oleh group owner (disini kita SGID nilai angkanya 2000), dan cuma bisa dihapus oleh chisa sebagai owner (sticky bit, nila angkanya 1000)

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
# For verifying
ls -l
```

## Case 8
Scheduling a systemd timer job that writes "hello folks" to syslog every monday through friday at 2 AM. Makesure this job is executed as the user chisha.

Buat jadawal di systemd timer untuk job menulis hello folks ke syslog setiap senin hingga jumat pada pukul 2 pagi, job ini di eksekusi oleh user chisa.
Noted: untuk systemd timer available hanay di rhel 10, di rhel 9 kita bisa menggunakan crontab, tapi bukan berarti di rhel 10 tidak ada crontab.

### Scheduling Job
```
# Use command loginctl for let a user keep running background services or processes even after logging out of the system, run this command as a root user
loginctl enable-linger chisha
# On login user chisha creates a directory in your home folder that systemd uses to store your user-level service (hint: individual) and timer units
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

# Restart hello.timer
systemctl restart hello.timer
# For checking we can see on the journalctl
cat journalctl | grep hello folks

```

##  Case 9
On server2, add the flatpak repository https://dl.flathub.flatpakrepo in such a away that it is accessible for user chisha only
As user chisha, install the gimp application form this repository, in such a way that it is accessible for this user only

Di server2, tambahkan repositori flatpak sesuai dengan url diatas, dikhususkan untuk user chisha saja, dan juga install gimp application hanya untuk user chisa saja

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
flatpak install --user flathub gimp.org.GIMP
# For update
flatpak update
# For search
Flatpak search
# for see all flakpak installed
flatpak list
```

##  Case 10
On server2, create the directories /homes/user1 and /homes/user2. Use NFS to share these directories and ensure the firewall does not block to these directories.
On server1, create a solution that automatically, on-demand mounts server2:/homes/user1 on /home/user1 and automatically, on-demand mounts server2:/homes/user2 on /home/user2.

Di server 2 buat directory untuk sharing dengan nama /homes/user1 dan /homes user2, kita perlu menggunakan nfs untuk sharing direkroi ini, dan pastikan tidak diblokir oleh firewalld.
Di server1 buat solusi agar server 1 bisa otomatis akses direktori di server2 baik itu /homes/user1 dan /homes/user2

### Managing Autofs Solution
- On server 2
```
# Install nfs on server2, use a root user 
dnf isntall -y nfs-utils
# Dont forget to enable and starting this service
systemctl start nfs-server
systemctl enable --now nfs-server
systemctl status nfs-server
# Makesure the server2 as a nfs server
vi /etc/host
127.0.0.1   localhost localhost.localdomain localhost4 localhost4.localdomain4  nfsserver
::1         localhost localhost.localdomain localhost6 localhost6.localdomain6  nfsserver
# Create a directory /homes/user1 and /homes/user2
mkdir -p /homes/user{1,2}
# Create file /etc/exports, mounting the directory above for sharing directories, add the following entri, the rw for read and write, the server1 can acess create and delete file on this directories
/homes *(rw,no_root_squash)
# Makesure the firewalld tidak memblokir akses direktori
firewall-cmd --add-service=nfs --permanent
firewall-cmd --add-service=rpc-bind --permanent
firewall-cmd --add-service=mountd --permanent
# For applying this all configuration we can restart this service
systemctl restart nfs-server
```

- On server1
```
# Create a solution for automatically mount, we can use autofs, install autofs in user root
dnf install -y autofs
# Dont forget to enable and starting this service
systemctl start autofs
systemctl enable --now autofs
systemctl status autofs
# Setting configuration /etc/auto.master, for add mapping for mounting
/homes  /etc/auto.homes
# Create file configuration with name /etc/auto.homes and add the follwoing entri
# the format is <key> all files/subdirectoris in /homes replace with *,   <options> read and write -rw, if the task just want readonly we can use -ro   <location> server2:/homes/&, & its meaning the place holder for the name directories
*       -rw     server2:/homes/&
# For applying this all configuration we can restart this service
systemctl restart autofs
# For verify we can try to access the homes directories on server1
cd /homes/user1
cd /homes/user2
```

## Case 11
Setting time, configure server1 and server2 as an NTP client for pool.ntp.org

Setting waktu dengan NTP server, di server1 dan server2 menggunakan source time pool.ntp.org, ini bisa fleksible sesuai dengan source dari task exam nanti, add notes pool artinya kumpulan jadi kita menggunakan semua source time (kumpulan 'pool') dan jika salah satu source time mati kita bisa pakai source yang lain

## Setting time with NTP
- Both server
```
# Makesure the chrony was installed
systemctl status chronyd
# Add the entri 'pool' on the configuration /etc/chrony.conf
# Use public servers from the pool.ntp.org project.
# Please consider joining the pool (https://www.pool.ntp.org/join.html).
pool pool.ntp.org iburst
# restart the chrony service
systemctl restart chronyd
# For display chronyc details
chronyc tracking
```

## Case 12
Ensure that the Apache web server is installed on server2 and configure it to offer access on port 82
Copy the file /etc/hosts to /tmp/hosts and hen move /tmp/hosts to the directoriy /var/www/html/hosts and ensure this file can be accessed by the apache web server.

Pastikan apache web server sudah terinstall dan configurasi untuk access dengan port 82. Untuk content yang akan di akses di webserver ini akan menggunakan isi dari /etc/hosts maka dari itu copy /etc/hosts ke /tmp/hosts dan pindah directory /tmp/hosts ke /var/www/html (ini adalah default directory content di httpd)

### Managing SELinux
- On Server2
```
# Install the httpd server
dnf install -y httpd
# Dont forget to enable and starting this service
systemctl start httpd
systemctl enable --now httpd
systemctl status httpd
# Setting the listen port from default 80 to 82 on configuration
vi /etc/httpd/conf/httpd.conf
Listen 82
# Setting for SELinux with semanage port for permission access port
semanage port -a -t http_port_t -p tcp 82
# Copy the /etc/hosts to /tmp/hosts
cp /etc/hosts /tmp/hosts
# Move the /tmp/hosts to /var/www/html
scp /tmp/hosts root@localhost:/var/www/html
# Ensure that file can be access with permission form SELinux, this for labeling security, for real i cant remember all this syntax so i need to use man semanage fcontex, search the httpd and copy thats the example command
semanage fcontext -a -t httpd_sys_content_t "/var/www/html(/.*)?"
# For applying the semaange fcontext
restorecon -R -v /var/www/html
# Restarting the service and verify the status
systemctl restart httpd
systemctl status httpd
# For verifying we can access the web
curl http://10.100.36.62:82/hosts
```

## Case 13
Set up SSH passphrase based authentication which allows the root user to login from server1 to server2 without having to enter anything

Setting autentikasi dengan basis passphrase (ssh-key) dan pastikan kita bisa kases ke user root di server2 tanpa perlu enter apapun.

### Managing SSH Access
```
# Generate SSH-Key, press enter
ssh-keygen
# Copy the public key to server2
ssh-copy-id root@server2
# On the server2 iopen ythe file configuration and uncomment the line of PermitRootLogin yes, and also Passw0rdAuthentication no
PermitRootLogin yes
Passw0rdAuthentication no
# Restart the sshd service, and maksure enable
systemctl restart sshd
systemctl enable --now sshd
systemctl status sshd
# Verifying with trying login from server1, if the success we can login without enter anything
ssh root@server2
```

## Case 14
On server2, finding all files in the /usr directory that have either the SUID either the SGID permission set and a size smaller than 100KiB
Copy these files to /root/sugidfiles

Di server2, temukan semua file yang ada di direktori /usr yang memiliki permission  SUID atau SGID anggap saja (dan) dan memiliki size kurang dari 100KiB

### Finding files
```
# Create a directory
mkdir /root/sugidfiles
# Find the file who have SUID Permission an size smaller than 100Kib
find /usr -perm /4000 -size -100k
# Find the file who have SGID Permission an size smaller than 100Kib
find /usr -perm /6000 -size -100k
# Copy these files to /root/sugidfiles
find / -perm /6000 -size -100k -type f > /root/sugidfiles
```

## Case 15
On server2, find all files in the /etc directory and its subdirectories that contain the text "Administrator" or "administrator"
Write the names of these files, as well as the lines with the matching text to the file /root/administratorfiles.txt

Di server2 temukan semua file di direktori /etc dan subsdirecorynya yang memiliki baris atau text Administrator dan administrator dan salin ke file /root/administratorfiles.txt

### Finding Patterns in Files
```
# For finding the files with name Administrator and administrator in drectory /etc, use * for showing all like the pattern
grep -R '[Aa]dministrator' /etc/*
# Write the names of these files in /root/administratorfiles.txt
grep -R '[Aa]dministrator' /etc/* > /root/administratorfiles.txt
```




