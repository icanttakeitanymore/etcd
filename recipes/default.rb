user node['etcd']['user'] do
  action [:create, :modify]
  manage_home false
  shell '/bin/false'
end

group node['etcd']['group'] do
  action :create
end

[
  node['etcd']['paths']['config_dir'],
  node['etcd']['paths']['data_root'],
  node['etcd']['paths']['data_dir'],
  node['etcd']['paths']['wal_dir'],
].each do |dir|
  directory dir do
    owner node['etcd']['user']
    group node['etcd']['group']
    mode '0750'
    action :create
  end
end

version = node['etcd']['version']

install_dir = "/opt/etcd/#{version}"
archive_path = "/tmp/etcd-#{version}.tar.gz"

etcd_bin = "#{install_dir}/etcd"
etcdctl_bin = "#{install_dir}/etcdctl"

remote_file archive_path do
  source node['etcd']['binary']['link']
  checksum node['etcd']['binary']['checksum']
  mode '0644'
  action :create
end

archive_file archive_path do
  destination install_dir
  strip_components 1
  action :extract
end

link node['etcd']['paths']['etcd_bin'] do
  to etcd_bin
end

link node['etcd']['paths']['etcdctl_bin'] do
  to etcdctl_bin
end

cluster_exists = ::Dir.exist?("#{node['etcd']['paths']['data_dir']}/member")
state = cluster_exists ? 'existing' : 'new'
#
# TLS certificates from Vault
#

pki_role = node['etcd']['pki']['role'] or 'k8s_node'
pki_mount = node['etcd']['pki']['mount'] or node['kube']['vault_mount']

bao_pki_cert 'etcd' do
  role pki_role
  cn node['fqdn']
  mount pki_mount

  issuing_ca  node['etcd']['certs']['ca']
  certificate node['etcd']['certs']['cert']
  private_key node['etcd']['certs']['key']

  owner node['etcd']['user']
  group node['etcd']['group']
end

#
# Etcd arguments
#
paths = node['etcd']['paths']
certs = node['etcd']['certs']

template '/etc/etcd/etcd.env' do
  source 'etcd.env.erb'
  owner node['etcd']['user']
  group node['etcd']['group']
  mode '0640'
  variables(
    fqdn: node['fqdn'],
    ip: node['ipaddress'],
    data_dir: paths['data_dir'],
    wal_dir: paths['wal_dir'],
    cert: certs['cert'],
    key: certs['key'],
    ca: certs['ca'],
    initial_cluster: node['etcd']['initial_cluster'],
    initial_cluster_state: state
  )
  notifies :restart, 'service[etcd]', :delayed
end

systemd_unit 'etcd.service' do
  content({
            Unit: {
              Description: 'etcd',
              After: 'network.target',
            },
            Service: {
              Type: 'simple',
              User: node['etcd']['user'],
              Group: node['etcd']['group'],
              WorkingDirectory: paths['data_dir'],
              EnvironmentFile: '/etc/etcd/etcd.env',
              ExecStart: node['etcd']['paths']['etcd_bin'],
              Restart: 'always',
            },
            Install: {
              WantedBy: 'multi-user.target',
            }
          })
  action [:create, :enable, :start]
end

service 'etcd' do
  action [:enable, :start]
end
