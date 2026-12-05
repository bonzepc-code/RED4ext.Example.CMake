module TaggedEnemyHPBars

import Codeware.*

public class TaggedHPSettings extends ScriptableSystem {
  @runtimeProperty("ModSettings.mod", "Tagged Enemy HP Bars")
  @runtimeProperty("ModSettings.category", "General")
  @runtimeProperty("ModSettings.displayName", "Enable Mod")
  @runtimeProperty("ModSettings.description", "Displays HP bars above all tagged enemies or the currently targeted tagged enemy.")
  public let modEnabled: Bool = true;

  @runtimeProperty("ModSettings.mod", "Tagged Enemy HP Bars")
  @runtimeProperty("ModSettings.category", "General")
  @runtimeProperty("ModSettings.displayName", "Display Mode")
  @runtimeProperty("ModSettings.description", "All Tagged: Show all tagged enemies / Target Only: Show only currently targeted enemy")
  @runtimeProperty("ModSettings.displayValues", "\"All Tagged\", \"Target Only\"")
  public let displayMode: TaggedHPDisplayMode = TaggedHPDisplayMode.All;

  @runtimeProperty("ModSettings.mod", "Tagged Enemy HP Bars")
  @runtimeProperty("ModSettings.category", "General")
  @runtimeProperty("ModSettings.displayName", "Max Display Distance (m)")
  @runtimeProperty("ModSettings.description", "Maximum distance from player to show HP bars")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "10.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let maxDistance: Float = 80.0;

  @runtimeProperty("ModSettings.mod", "Tagged Enemy HP Bars")
  @runtimeProperty("ModSettings.category", "Keybind")
  @runtimeProperty("ModSettings.displayName", "Toggle Display Mode Key")
  @runtimeProperty("ModSettings.description", "Click and press any key or controller button to bind (IK_None = disabled)")
  public let toggleKey: EInputKey = EInputKey.IK_None;

  @runtimeProperty("ModSettings.mod", "Tagged Enemy HP Bars")
  @runtimeProperty("ModSettings.category", "HP Bar Color (RGB)")
  @runtimeProperty("ModSettings.displayName", "Red")
  @runtimeProperty("ModSettings.description", "Allows you to change the color of the HP bar.")
  @runtimeProperty("ModSettings.step", "0.05")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "1.0")
  public let colorR: Float = 1.0;

  @runtimeProperty("ModSettings.mod", "Tagged Enemy HP Bars")
  @runtimeProperty("ModSettings.category", "HP Bar Color (RGB)")
  @runtimeProperty("ModSettings.displayName", "Green")
  @runtimeProperty("ModSettings.description", "Allows you to change the color of the HP bar.")
  @runtimeProperty("ModSettings.step", "0.05")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "1.0")
  public let colorG: Float = 0.75;

  @runtimeProperty("ModSettings.mod", "Tagged Enemy HP Bars")
  @runtimeProperty("ModSettings.category", "HP Bar Color (RGB)")
  @runtimeProperty("ModSettings.displayName", "Blue")
  @runtimeProperty("ModSettings.description", "Allows you to change the color of the HP bar.")
  @runtimeProperty("ModSettings.step", "0.05")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "1.0")
  public let colorB: Float = 0.0;

  @runtimeProperty("ModSettings.mod", "Tagged Enemy HP Bars")
  @runtimeProperty("ModSettings.category", "Appearance")
  @runtimeProperty("ModSettings.displayName", "Bar Base Width")
  @runtimeProperty("ModSettings.description", "Allows you to change the size of the HP bar.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "20.0")
  @runtimeProperty("ModSettings.max", "100.0")
  public let barBaseWidth: Float = 70.0;

  @runtimeProperty("ModSettings.mod", "Tagged Enemy HP Bars")
  @runtimeProperty("ModSettings.category", "Appearance")
  @runtimeProperty("ModSettings.displayName", "Bar Base Height")
  @runtimeProperty("ModSettings.description", "Allows you to change the size of the HP bar.")
  @runtimeProperty("ModSettings.step", "1.0")
  @runtimeProperty("ModSettings.min", "3.0")
  @runtimeProperty("ModSettings.max", "20.0")
  public let barBaseHeight: Float = 10.0;

  @runtimeProperty("ModSettings.mod", "Tagged Enemy HP Bars")
  @runtimeProperty("ModSettings.category", "Appearance")
  @runtimeProperty("ModSettings.displayName", "Max Scale (Close)")
  @runtimeProperty("ModSettings.description", "Sets the maximum size limit to which the HP bar expands when approaching an enemy.")
  @runtimeProperty("ModSettings.step", "0.05")
  @runtimeProperty("ModSettings.min", "0.5")
  @runtimeProperty("ModSettings.max", "3.0")
  public let maxScale: Float = 1.65;

  @runtimeProperty("ModSettings.mod", "Tagged Enemy HP Bars")
  @runtimeProperty("ModSettings.category", "Appearance")
  @runtimeProperty("ModSettings.displayName", "Min Scale (Far)")
  @runtimeProperty("ModSettings.description", "Sets the minimum size limit to which the HP bar shrinks when moving away from an enemy.")
  @runtimeProperty("ModSettings.step", "0.05")
  @runtimeProperty("ModSettings.min", "0.1")
  @runtimeProperty("ModSettings.max", "1.0")
  public let minScale: Float = 0.65;

  @runtimeProperty("ModSettings.mod", "Tagged Enemy HP Bars")
  @runtimeProperty("ModSettings.category", "Appearance")
  @runtimeProperty("ModSettings.displayName", "Vertical Screen Offset (px)")
  @runtimeProperty("ModSettings.description", "Allows you to specify the vertical position of the HP bar.")
  @runtimeProperty("ModSettings.step", "1.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "150.0")
  public let screenOffsetY: Float = 18.0;

  public func GetModeSwitchMessage(mode: TaggedHPDisplayMode) -> String {
    if Equals(mode, TaggedHPDisplayMode.All) {
      return "Tagged HP Mode: All Tagged";
    }
    return "Tagged HP Mode: Target Only";
  }

  private func OnAttach() -> Void {
    ModSettings.RegisterListenerToClass(this);
  }

  private func OnDetach() -> Void {
    ModSettings.UnregisterListenerToClass(this);
  }

  public func CycleDisplayMode() -> Void {
    if Equals(this.displayMode, TaggedHPDisplayMode.All) {
      this.displayMode = TaggedHPDisplayMode.TargetOnly;
    } else {
      this.displayMode = TaggedHPDisplayMode.All;
    }
  }

  public func GetBarColor() -> HDRColor {
    return new HDRColor(this.colorR, this.colorG, this.colorB, 1.0);
  }
}

