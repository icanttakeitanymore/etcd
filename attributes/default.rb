# etcd user / group
default['etcd']['user']  = 'etcd'
default['etcd']['group'] = 'etcd'

# etcd binary download links & checksums
default['etcd']['version'] = '3.6.10'
default['etcd']['os'] = 'linux'
default['etcd']['arch'] = 'amd64'

default['etcd']['checksum'] = 'ed579fafab5701e3aaa95509969e7bc74776a4ae5269d32e3928408b406456ec'

default['etcd']['binary'] = {
  'link' => "https://github.com/etcd-io/etcd/releases/download/v#{node['etcd']['version']}/etcd-v#{node['etcd']['version']}-#{node['etcd']['os']}-#{node['etcd']['arch']}.tar.gz",
  'checksum' => node['etcd']['checksum'],
}

default['etcd']['paths'] = {
  etcd_bin: '/usr/local/bin/etcd',
  etcdctl_bin: '/usr/local/bin/etcdctl',
  config_dir: '/etc/etcd',
  data_root: '/usr/local/share/etcd',
  data_dir: '/usr/local/share/etcd/data',
  wal_dir: '/usr/local/share/etcd/wal',
}

default['etcd']['certs'] = {
  ca: '/etc/etcd/ca.pem',
  cert: '/etc/etcd/cert.pem',
  key: '/etc/etcd/priv_key.pem',
}

# cluster config (override externally)
# like this override['etcd']['initial_cluster'] = '01.node=https://01.node:2380,02.node=https://02.node:2380,03.node=https://03.node:2380'

default['etcd']['initial_cluster'] = nil
default['etcd']['pki']['mount'] = nil
default['etcd']['pki']['role'] = nil
