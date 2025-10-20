# rhcsa-preparation EXAM RHEL10
## Berikut adalah contoh example task exam 
### Prerequisted :
- 2 server
- OS rhel 10

### Skenario, buat user dengan nama rhcsa1 dan rhcsa 2 pastikan memiliki hak root / administrator
#### Create hostname server1.example.com & server2.example.com
```
# run this command to each server
hostnamectl set-hostname server1.example.com
hostnamectl set-hostname server2.example.com
```
#### Create user administrative with name anna
```
# running this follow command with root user
useradd anna
# wheel is a Administrator gorup in rhel or linux
usermod -aG wheel anna
# for verify
sudo whoami
```
### Makesere both server can resolution 
```
# Add entries each server in file configuration /etc/host, use root user for editting file configuration or u can use sudo
vi /etc/hosts
10.100.36.199  server1.example.com
```

### remove the root password with rd.break

