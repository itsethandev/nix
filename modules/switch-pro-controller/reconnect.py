import dbus
from dbus.mainloop.glib import DBusGMainLoop
from gi.repository import GLib

DEVICE = "org.bluez.Device1"
PROPERTIES = "org.freedesktop.DBus.Properties"
DBusGMainLoop(set_as_default=True)
bus = dbus.SystemBus()
pending = set()


def schedule(path):
    # A failed Connect can emit another authentication failure. Keep one
    # retry budget per device until the last attempt has settled.
    if path not in pending:
        pending.add(path)
        GLib.timeout_add_seconds(3, check, path, 0)


def check(path, attempts):
    device = bus.get_object("org.bluez", path, introspect=False)
    try:
        props = device.GetAll(DEVICE, dbus_interface=PROPERTIES)
    except dbus.DBusException:
        pending.remove(path)
        return

    if not (
        props.get("Modalias", "").startswith("usb:v057Ep2009d")
        and props.get("Trusted")
        and props.get("Bonded")
        and not props.get("Blocked")
    ):
        pending.remove(path)
        return

    if props["Connected"] or attempts == 2:
        if attempts:
            result = "connected" if props["Connected"] else "still disconnected"
            print(f"{path}: {result}; retries={attempts}")
        pending.remove(path)
        return

    def settled(error=None):
        if error:
            print(f"{path}: Connect failed: {error}")
        # BlueZ can report success just before the link drops.
        GLib.timeout_add_seconds(3, check, path, attempts + 1)

    device.Connect(dbus_interface=DEVICE, reply_handler=settled, error_handler=settled)


def changed(interface, changes, invalidated, path):
    if any(changes.get(key) for key in ("Bonded", "Paired", "Trusted")):
        schedule(path)


def disconnected(reason, message, path):
    if reason in ("org.bluez.Reason.Authentication", "org.bluez.Reason.Timeout"):
        schedule(path)


bus.add_signal_receiver(
    changed, "PropertiesChanged", PROPERTIES, "org.bluez", arg0=DEVICE, path_keyword="path"
)
bus.add_signal_receiver(
    disconnected, "Disconnected", DEVICE, "org.bluez", path_keyword="path"
)
GLib.MainLoop().run()
