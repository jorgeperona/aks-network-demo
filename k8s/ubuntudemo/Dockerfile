FROM ubuntu

RUN apt-get update && apt-get install -y openssh-server inetutils-ping net-tools nano curl dnsutils iproute2 traceroute
RUN curl -sL https://aka.ms/InstallAzureCLIDeb | bash
RUN mkdir /var/run/sshd
RUN echo 'root:AK$D3m0' | chpasswd
RUN sed -i 's/#*PermitRootLogin prohibit-password/PermitRootLogin yes/g' /etc/ssh/sshd_config

# SSH login fix. Otherwise user is kicked off after login
RUN sed -i 's@session\s*required\s*pam_loginuid.so@session optional pam_loginuid.so@g' /etc/pam.d/sshd

ENV NOTVISIBLE="in users profile"
RUN echo "export VISIBLE=now" >> /etc/profile

EXPOSE 22
CMD ["/usr/sbin/sshd", "-D"]