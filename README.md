# rhcsa-preparation EXAM RHEL10

### Prerequisted :
- 2 server
- OS rhel 10

### Following this scenario
#### referense from : http://10.20.10.251:8001/courses/rhcsa

#### For network configuration i prefer to use nmtui (NetworkManager UI) to set set network configuration
```
# user user root for administartor access, or u can use sudo for privillage access
# 
nmui
```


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
# for verify, use the following command 
sudo whoami
```
### Makesere both server can resolution 
```
# Add entries each server in file configuration /etc/host, use root user for editting file configuration or u can use sudo
vi /etc/hosts
10.100.36.199  server1.example.com
```

### remove the root password with rd.break
```
# Follwing this command for reboot
sudo reboot
# U can press "arrow" for disturb prosessing start and enter to edit grub with press "e"
#
```

