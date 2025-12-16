#### Case 1
install httpd and configure it to run on port 82

install httpd dan konfigurasi agar running di port 82
```
#Install httpd server with user root
dnf install -y httpd
# For enable the service, that's mean service can active even after reboot
systemctl enable --now httpd
systemctl start httpd
systemctl status httpd
# Enetering the file confuration for editing Listen port, domt forget :wq! for saving
vi /etc/httpd/conf/httpd.conf
Listen 82
# Add allow permission from SELinux
semanage port -a -t http_port_t -p tcp 82
# Restart the service
Systemctl restart httpd
# Verify the web server can be access on port 82
curl http://localhost:82
```

#### Case 2
create user lori with UID 1100 and set her shell to /sbin/nologin

buat user dengan nama lori dengan UID 1100 dan pastikan dia tidak bisa login dengan mengatur shell /sbin/nologin
```
useradd -s /sbin/nologin -u 1100 lori
```

#### Case 3
find all files in the /etc directory that have lines starting with either "Administrator" or "administrator" (but no caps on other positions) and write a list of the absolute filenames to /tmp/stratorfiles.txt

temukan semua file yang berada di direktori /etc yang memeiliki baris Administrator maupun administrator (disini artinya keduanya) tidak eduli berada diposisi manapun dan tulis hasil pencarian file ke /tmp/stratorfiles.txt
```
grep -R '*Administartor*' -o '*administrator*' /etc* > /tmp/stratorfiles.txt
```

#### Case 4
create a symbolic link with the name /tmp/hosts, pointing to /etc/hosts
buat symbolyc link dengan nama /tmp/host untuk pointing ke /etc/hosts
```
ln -s /etc/hosts /tmp/hosts
```

#### Case 5
create a group sales, and a shared group directory /data/sales. Ensure that all new files in this directory are group-owned by the group sales. Make users linda and lisa member of the group sales and ensure that all users can only delete their own files. User linda should be able to delete all files. 

buat group sales dan direktori group untuk sharing dengan nama /data/sales, pastikan semua files baru di direktori ini dimiliki oleh group sale (SGID). Pastikan linda dan lisa adalah member dari group sales, pastikan juga semua user hanya bisa delete file mereka sendiri, user linda harus bisa menghapus semua file (pemilik direkrori)
```
# U can running this following command with user root
# Makeuser user and group available, or just create them
# Create group sales
groupadd sales
# Create user, and entering to group sales
useradd linda -G sales
useradd lisa -G sales
# Create directory /data/sales
mkdir -p /data/sales
# Enetering directory /data
cd /data
# Create ownership of the directory
chwon linda:sales sales
# Change the permision of file with SUID and SGID and also permission of access
chmod 7770 sales
```

#### Case 6
Create an LVM volume with the name lvlab and a size of 50 extents. If necessary, grow an existing volume group to do so, or add a new storage device to you system to create the volume group. Format the volume with the XFS filesystem and mount it persistently on the directory /lvlab. Ensure that no executable files can be started from this volume. If you succeed in making the persistent mount without using /etc/fstab, you will get 10 bonus points. 

Buat LVM volume (logical volume) dengan nama lvlab dengan memiliki extent 50, kita juga perlu untuk membuat volume group (disini terjadi perhitungan yang akan saya jelaskan di comamnd), perlu juga untuk menambah disk baru, format volume dengan tipe xfs dan mounting secara permanan di direktori /lvlab. Patikan files dari volum ini no executable, jika berhasil tanpa menggunakan /etc/fstab akan mendapatkan bonus (maaf saat ini kita akan fokus pakai fstab saja)
```
# Create new disk, as example with name sdb1 and have 1GB size
fdisk /dev/sdb
press n for new, add +1G, after that press t for type we can write lvm and then press w for write new file system table
# Create Volume group, i want to tell you why i use extent 8, becaus ethe default is 4MiB, to make a file system format atleast we have size larger than 300 this meaning of the extent of Volume group x Logical volume (8x50=400 < 300)
vgcreate -s 8MiB vglab /dev/sdb1
# Create logical volume
lvcreate -n lvlab -l 50 vglab
# Create the format file system
mkfs.xfs /dev/vglab/lvlab
# Create directory /lvlab for mounting
mkdir /lvlab
# Mount persistenly on /etc/fstab, dont forget to :wq!
/dev/vglab/lvlab     /lvlab  xfs  defaults,noexec  0 0
# After all reboot the server
reboot
```

#### Case 7
set the recommended tuned profile for your system 

setting rekomendasi tuned profile untuk system
```
# For sarching the recommend
tuned-adm recommend
# Change the profile as example the output of recommend is virtual-guest
tuned-adm profile virtual-guest
# For see the all profile and the current profile
tuned-adm profile
```

#### Case 8
write a list of all files that have either the SUID or SGID permission set to /root/sugidfiles.txt

tulis list semua file yang memiliki permission suid dan sgid ke /root/sugidfiles.txt
```
find / -perm /6000 -type f > /root/sugidfiles.txt 2>/dev/null
```

#### Case 9
write a script /root/sugidcheck that executes every day at 1AM, using cron. Run this as a user cron job for user root. The script should generate a list of all files that have either the SUID and SGID permissions set. It should next compare this list with the content of the files in /root/sugidfiles.txt. If new files were found, the script should write a message to the system logging, with the text NEW SUID OR SGID FILES WERE FOUND. To test the working of the script, create the file /tmp/testfile and add the SUID permission to its default permissions.

tulis scrip /root/sugidcheck yang akan dieksekusi setiap jam 1 pagi, dengan cron, jalankan job ini di user root, script berfungsi untuk generate semua files yang memliki permission SUID dan SGID lalu kita bandingkan dengan file  /root/sugidfiles.txt, jika terdapat file baru yang ditemukan setelah script dijalankan, script harus menulis pesan ke system logging dengan teks NEW SUID OR SGID FILES WERE FOUND, untuk mengecek apakah berjalan dengan benar kita membuat file /tmp/testfile dan berikan SUID sebagai default permission
```
# Create a file script
touch /root/sugidcheck.sh
# Give permission to execute file
chmod +x sugidcheck.sh
# If wanna check or running manual
./sugidcheck.sh
# Create cron for scheduling the job, use root as the current user
crontab -e
# And then add the entri on the file cofiguration
0 1 * * *  /root/sugidcheck.sh
# For verify crontab is success we can see at /var/log/cron
cat /var/log/cron
```
