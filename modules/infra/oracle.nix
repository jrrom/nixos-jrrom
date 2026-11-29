{ config, ... }:
let
  c = config.constants;
  compartment = "\${var.compartment_ocid}";
  vcn = "\${oci_core_vcn.main.id}";

  # Open a port to the internet. Proto: 6 = TCP, 17 = UDP.
  allow = proto: port: {
    protocol = toString proto;
    source = "0.0.0.0/0";
    source_type = "CIDR_BLOCK";
    ${if proto == 17 then "udp_options" else "tcp_options"} = {
      min = port;
      max = port;
    };
  };
in
{
  infra = {
    # --- Lookups ---
    data.oci_identity_availability_domains.ads.compartment_id = compartment;

    # Latest Ubuntu 24.04 ARM image: only used when the VM is first created
    data.oci_core_images.ubuntu_arm = {
      compartment_id = compartment;
      operating_system = "Canonical Ubuntu";
      operating_system_version = "24.04";
      shape = "VM.Standard.A1.Flex";
      filter = {
        name = "display_name";
        values = [ "^.*Ubuntu.*24\\.04.*aarch64.*$" ];
        regex = true;
      };
      sort_by = "TIMECREATED";
      sort_order = "DESC";
    };

    # --- Network ---
    resource.oci_core_vcn.main = {
      compartment_id = compartment;
      cidr_block = "10.0.0.0/16";
      dns_label = "mainvcn";
      display_name = "tofu-vcn";
    };

    resource.oci_core_internet_gateway.main = {
      compartment_id = compartment;
      vcn_id = vcn;
      enabled = true;
      display_name = "tofu-internet-gateway";
    };

    resource.oci_core_route_table.public = {
      compartment_id = compartment;
      vcn_id = vcn;
      display_name = "tofu-public-route-table";
      route_rules = [
        {
          destination = "0.0.0.0/0";
          destination_type = "CIDR_BLOCK";
          network_entity_id = "\${oci_core_internet_gateway.main.id}";
        }
      ];
    };

    resource.oci_core_security_list.public = {
      compartment_id = compartment;
      vcn_id = vcn;
      display_name = "tofu-public-security-list";
      ingress_security_rules = [
        (allow 6 22) # SSH
        (allow 17 51820) # WireGuard
        (allow 6 80) # HTTP
        (allow 6 443) # HTTPS
      ];
      egress_security_rules = [
        {
          protocol = "all";
          destination = "0.0.0.0/0";
          destination_type = "CIDR_BLOCK";
        }
      ];
    };

    resource.oci_core_subnet.public = {
      compartment_id = compartment;
      vcn_id = vcn;
      cidr_block = "10.0.0.0/24";
      route_table_id = "\${oci_core_route_table.public.id}";
      security_list_ids = [ "\${oci_core_security_list.public.id}" ];
      prohibit_public_ip_on_vnic = false;
      display_name = "tofu-public-subnet";
    };

    # --- VM --- Always Free A1: 2 OCPU / 12 GB / 200 GB boot volume
    resource.oci_core_instance.server = {
      availability_domain = "\${data.oci_identity_availability_domains.ads.availability_domains[0].name}";
      compartment_id = compartment;
      display_name = "tofu-free-arm-deux";
      shape = "VM.Standard.A1.Flex";
      shape_config = {
        ocpus = 2;
        memory_in_gbs = 12;
      };
      create_vnic_details = {
        subnet_id = "\${oci_core_subnet.public.id}";
        assign_public_ip = true;
      };
      # Ubuntu's login key, only for the first nixos-anywhere run
      metadata.ssh_authorized_keys = builtins.concatStringsSep "\n" c.sshKeys;
      source_details = {
        source_id = "\${data.oci_core_images.ubuntu_arm.images[0].id}";
        source_type = "image";
        boot_volume_size_in_gbs = 200;
      };
      preserve_boot_volume = false;

      # Both only matter at creation. Without this, a newer Ubuntu image or a
      # changed key would make OpenTofu destroy and recreate the VM.
      lifecycle.ignore_changes = [
        "source_details"
        "metadata"
      ];
    };

    output.public_ip.value = "\${oci_core_instance.server.public_ip}";
    output.instance_id.value = "\${oci_core_instance.server.id}";
  };
}
