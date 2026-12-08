# Hibernation (suspend-to-disk) using an 8 GiB swapfile.
#
# nixos-unstable always uses systemd in the initrd and this machine boots via
# UEFI (Limine). Before hibernating, systemd records the swapfile's device and
# physical offset in the EFI variable `HibernateLocation`; on the next boot
# `systemd-hibernate-resume` reads that variable and restores the image. No
# `resume_offset=` kernel parameter is needed.
#
# The hibernation image must fit in the swapfile. With 16 GiB of RAM, 8 GiB is
# only enough when roughly 8 GiB or less is in use. If `systemctl hibernate`
# reports that there is not enough swap space, raise `size` to 16384.
{ ... }:
{
  swapDevices = [
    {
      device = "/swapfile";
      size = 8192; # MiB
      # zram has priority 100, so it is used for normal swapping first; the
      # swapfile is the fallback and the hibernation target.
      priority = 10;
    }
  ];

  # Deliberately do NOT set boot.resumeDevice. NixOS would add `resume=` to the
  # kernel command line, and systemd prefers that (with offset 0) over the EFI
  # `HibernateLocation` variable, which would break resume from a swapfile.
}
