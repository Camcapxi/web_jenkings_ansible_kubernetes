FROM centos:7

# Fix repos (CentOS vault)
RUN sed -i 's/mirrorlist/#mirrorlist/g' /etc/yum.repos.d/CentOS-* && \
    sed -i 's|#baseurl=http://mirror.centos.org|baseurl=http://vault.centos.org|g' /etc/yum.repos.d/CentOS-*

# Install Apache and tools
RUN yum install -y httpd wget unzip && yum clean all

WORKDIR /var/www/html

# Download and unpack template
RUN wget https://www.tooplate.com/zip-templates/2121_wave_cafe.zip && \
    unzip 2121_wave_cafe.zip && \
    cp -r 2121_wave_cafe/* . && \
    rm -rf 2121_wave_cafe 2121_wave_cafe.zip

# Expose HTTP only
EXPOSE 80

# Start Apache
CMD ["/usr/sbin/httpd", "-D", "FOREGROUND"]
