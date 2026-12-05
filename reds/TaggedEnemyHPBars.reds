module TaggedEnemyHPBars

import Codeware.*

native func TEHP_ComputeEffectiveFov(baseFovDeg: Float, zoomFactor: Float) -> Float
native func TEHP_ComputeDistScale(distToPlayer: Float, zoomFactor: Float, minScale: Float, maxScale: Float) -> Float

public enum TaggedHPDisplayMode {
  All = 0,
  TargetOnly = 1
}

public class TaggedNPCTracker extends ScriptableSystem {
  private let m_npcs: array<wref<NPCPuppet>>;

  public func RegisterNPC(npc: wref<NPCPuppet>) -> Void {
    if !IsDefined(npc) {
      return;
    }
    let id: EntityID = npc.GetEntityID();
    let i: Int32 = 0;
    let count: Int32 = ArraySize(this.m_npcs);
    while i != count {
      if IsDefined(this.m_npcs[i]) && this.m_npcs[i].GetEntityID() == id {
        return;
      }
      i += 1;
    }
    ArrayPush(this.m_npcs, npc);
  }

  public func UnregisterNPC(npc: wref<NPCPuppet>) -> Void {
    if !IsDefined(npc) {
      return;
    }
    let id: EntityID = npc.GetEntityID();
    let i: Int32 = ArraySize(this.m_npcs) - 1;
    while i >= 0 {
      if !IsDefined(this.m_npcs[i]) || this.m_npcs[i].GetEntityID() == id {
        ArrayErase(this.m_npcs, i);
      }
      i -= 1;
    }
  }

  public func GetActiveNPCs() -> array<wref<NPCPuppet>> {
    let i: Int32 = ArraySize(this.m_npcs) - 1;
    while i >= 0 {
      if !IsDefined(this.m_npcs[i]) {
        ArrayErase(this.m_npcs, i);
      }
      i -= 1;
    }
    return this.m_npcs;
  }
}

@wrapMethod(NPCPuppet)
protected cb func OnGameAttached() -> Bool {
  let result: Bool = wrappedMethod();
  let container: ref<ScriptableSystemsContainer> = GameInstance.GetScriptableSystemsContainer(this.GetGame());
  let tracker: ref<TaggedNPCTracker> = container.Get(n"TaggedEnemyHPBars.TaggedNPCTracker") as TaggedNPCTracker;
  if IsDefined(tracker) {
    tracker.RegisterNPC(this);
  }
  return result;
}

@wrapMethod(NPCPuppet)
protected cb func OnDetach() -> Bool {
  let container: ref<ScriptableSystemsContainer> = GameInstance.GetScriptableSystemsContainer(this.GetGame());
  let tracker: ref<TaggedNPCTracker> = container.Get(n"TaggedEnemyHPBars.TaggedNPCTracker") as TaggedNPCTracker;
  if IsDefined(tracker) {
    tracker.UnregisterNPC(this);
  }
  return wrappedMethod();
}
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

public class TaggedHPKeyListener extends ScriptableSystem {
  private let m_player: wref<PlayerPuppet>;

  public func Setup(player: wref<PlayerPuppet>) -> Void {
    this.m_player = player;
    GameInstance.GetCallbackSystem().RegisterCallback(n"Input/Key", this, n"OnKeyInput");
  }

  public func Teardown() -> Void {
    GameInstance.GetCallbackSystem().UnregisterCallback(n"Input/Key", this, n"OnKeyInput");
    this.m_player = null;
  }

  private cb func OnKeyInput(event: ref<KeyInputEvent>) -> Void {
    if !IsDefined(this.m_player) || GameInstance.GetSystemRequestsHandler().IsPreGame() {
      return;
    }

    let game: GameInstance = this.m_player.GetGame();
    let container: ref<ScriptableSystemsContainer> = GameInstance.GetScriptableSystemsContainer(game);
    let settings: ref<TaggedHPSettings> = container.Get(n"TaggedEnemyHPBars.TaggedHPSettings") as TaggedHPSettings;
    if !IsDefined(settings) {
      return;
    }

    let key: EInputKey = event.GetKey();
    let action: EInputAction = event.GetAction();

    if !Equals(settings.toggleKey, EInputKey.IK_None) && Equals(key, settings.toggleKey) && Equals(action, EInputAction.IACT_Press) {
      settings.CycleDisplayMode();
      this.m_player.SetWarningMessage(settings.GetModeSwitchMessage(settings.displayMode));
    }
  }
}
public class HPBarWidgetEntry {
  public let entityID: EntityID;
  public let root: ref<inkCanvas>;
  public let bg: ref<inkRectangle>;
  public let fill: ref<inkRectangle>;
  public let inUse: Bool;
}

public class TaggedHPRenderTick extends DelayCallback {
  public let system: wref<TaggedHPRenderSystem>;

  public func Call() -> Void {
    if IsDefined(this.system) {
      this.system.OnTick();
    }
  }
}

public class TaggedHPRenderSystem extends ScriptableSystem {
  private let m_player: wref<PlayerPuppet>;
  private let m_container: ref<inkCanvas>;
  private let m_pool: array<ref<HPBarWidgetEntry>>;
  private let m_tickID: DelayID;
  private let m_running: Bool;

  public func OnPlayerReady(player: wref<PlayerPuppet>) -> Void {
    this.m_player = player;
    this.m_running = true;
    this.ScheduleTick(1.0);
  }

  public func OnPlayerRemoved() -> Void {
    this.m_running = false;
    if IsDefined(this.m_player) {
      let delaySys: ref<DelaySystem> = GameInstance.GetDelaySystem(this.m_player.GetGame());
      if IsDefined(delaySys) {
        delaySys.CancelCallback(this.m_tickID);
      }
    }
    this.CleanupWidgets();
    this.m_player = null;
  }

  public func SetHudRoot(root: ref<inkCompoundWidget>) -> Void {
    if !IsDefined(root) || IsDefined(this.m_container) {
      return;
    }
    this.m_container = new inkCanvas();
    this.m_container.SetName(n"TaggedEnemyHPBarsContainer");
    this.m_container.SetAnchor(inkEAnchor.TopLeft);
    this.m_container.Reparent(root);
  }

  private func EnsureContainer() -> Bool {
    return IsDefined(this.m_container);
  }

  private func CleanupWidgets() -> Void {
    this.m_container = null;
    ArrayClear(this.m_pool);
  }

  private func ScheduleTick(delay: Float) -> Void {
    if !this.m_running || !IsDefined(this.m_player) {
      return;
    }
    let delaySys: ref<DelaySystem> = GameInstance.GetDelaySystem(this.m_player.GetGame());
    if IsDefined(delaySys) {
      let cb: ref<TaggedHPRenderTick> = new TaggedHPRenderTick();
      cb.system = this;
      this.m_tickID = delaySys.DelayCallback(cb, delay, false);
    }
  }

  public func OnTick() -> Void {
    if !this.m_running || !IsDefined(this.m_player) {
      return;
    }
    this.UpdateBars();
    this.ScheduleTick(0.016);
  }

  private func GetOrCreateBar(id: EntityID) -> ref<HPBarWidgetEntry> {
    let i: Int32 = 0;
    let count: Int32 = ArraySize(this.m_pool);
    while i != count {
      if this.m_pool[i].entityID == id {
        this.m_pool[i].inUse = true;
        return this.m_pool[i];
      }
      i += 1;
    }

    let canvas: ref<inkCanvas> = new inkCanvas();
    canvas.SetSize(new Vector2(70.0, 10.0));
    canvas.SetAnchor(inkEAnchor.TopLeft);
    canvas.Reparent(this.m_container);

    let bg: ref<inkRectangle> = new inkRectangle();
    bg.SetSize(new Vector2(70.0, 10.0));
    bg.SetTintColor(new HDRColor(0.02, 0.02, 0.02, 0.85));
    bg.Reparent(canvas);

    let fill: ref<inkRectangle> = new inkRectangle();
    fill.SetSize(new Vector2(68.0, 8.0));
    fill.SetMargin(new inkMargin(1.0, 1.0, 0.0, 0.0));
    fill.Reparent(canvas);

    let entry: ref<HPBarWidgetEntry> = new HPBarWidgetEntry();
    entry.entityID = id;
    entry.root = canvas;
    entry.bg = bg;
    entry.fill = fill;
    entry.inUse = true;
    ArrayPush(this.m_pool, entry);

    return entry;
  }

  private func WorldToScreen(worldPos: Vector4, camPos: Vector4, camRight: Vector4, camForward: Vector4, camUp: Vector4, fovDeg: Float) -> Vector2 {
    let rel: Vector4 = worldPos - camPos;
    let z: Float = Vector4.Dot(rel, camForward);
    if z <= 0.1 {
      return new Vector2(-1000.0, -1000.0);
    }
    let x: Float = Vector4.Dot(rel, camRight);
    let y: Float = Vector4.Dot(rel, camUp);

    let halfVFovRad: Float = Deg2Rad(fovDeg * 0.5);
    let tanHalfVFov: Float = TanF(halfVFovRad);

    let screenW: Float = 1920.0;
    let screenH: Float = 1080.0;
    let aspect: Float = screenW / screenH;
    let tanHalfHFov: Float = tanHalfVFov * aspect;

    let ndcX: Float = x / (z * tanHalfHFov);
    let ndcY: Float = y / (z * tanHalfHFov);

    let screenX: Float = (ndcX + 1.0) * 0.5 * screenW;
    let screenY: Float = (1.0 - ndcY) * 0.5 * screenH;

    return new Vector2(screenX, screenY);
  }
  private func UpdateBars() -> Void {
    if GameInstance.GetSystemRequestsHandler().IsPreGame() {
      return;
    }
    if !IsDefined(this.m_player) || !this.EnsureContainer() {
      return;
    }

    let game: GameInstance = this.m_player.GetGame();
    let container: ref<ScriptableSystemsContainer> = GameInstance.GetScriptableSystemsContainer(game);
    let settings: ref<TaggedHPSettings> = container.Get(n"TaggedEnemyHPBars.TaggedHPSettings") as TaggedHPSettings;
    let tracker: ref<TaggedNPCTracker> = container.Get(n"TaggedEnemyHPBars.TaggedNPCTracker") as TaggedNPCTracker;

    if !IsDefined(settings) || !IsDefined(tracker) {
      return;
    }

    let i: Int32 = 0;
    let poolCount: Int32 = ArraySize(this.m_pool);
    if !settings.modEnabled {
      while i != poolCount {
        this.m_pool[i].inUse = false;
        this.m_pool[i].root.SetVisible(false);
        i += 1;
      }
      return;
    }

    while i != poolCount {
      this.m_pool[i].inUse = false;
      i += 1;
    }

    let targetingSystem: ref<TargetingSystem> = GameInstance.GetTargetingSystem(game);
    let lookAtObj: ref<GameObject> = targetingSystem.GetLookAtObject(this.m_player, false, false);
    let lookedNPC: ref<NPCPuppet> = lookAtObj as NPCPuppet;
    let hasLookedNPC: Bool = IsDefined(lookedNPC) && ScriptedPuppet.IsActive(lookedNPC);

    let cameraSystem: ref<CameraSystem> = GameInstance.GetCameraSystem(game);
    let camTransform: Transform;
    cameraSystem.GetActiveCameraWorldTransform(camTransform);

    let camPos: Vector4 = Transform.GetPosition(camTransform);
    let camRight: Vector4 = Transform.GetRight(camTransform);
    let camForward: Vector4 = Transform.GetForward(camTransform);
    let camUp: Vector4 = Transform.GetUp(camTransform);

    let psmBB: ref<IBlackboard> = GameInstance.GetBlackboardSystem(game).GetLocalInstanced(this.m_player.GetEntityID(), GetAllBlackboardDefs().PlayerStateMachine);
    let zoomFactor: Float = 1.0;
    if IsDefined(psmBB) {
      zoomFactor = psmBB.GetFloat(GetAllBlackboardDefs().PlayerStateMachine.ZoomLevel);
    }

    let effectiveFovDeg: Float = TEHP_ComputeEffectiveFov(cameraSystem.GetActiveCameraFOV(), zoomFactor);

    let playerPos: Vector4 = this.m_player.GetWorldPosition();
    let statPools: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(game);
    let barColor: HDRColor = settings.GetBarColor();

    let rawNpcs: array<wref<NPCPuppet>> = tracker.GetActiveNPCs();
    let rawCount: Int32 = ArraySize(rawNpcs);

    let validNpcs: array<wref<NPCPuppet>>;
    let validDists: array<Float>;

    i = 0;
    while i != rawCount {
      let npc: wref<NPCPuppet> = rawNpcs[i];
      if IsDefined(npc) && npc.IsTaggedinFocusMode() && ScriptedPuppet.IsActive(npc) && !ScriptedPuppet.IsDefeated(npc) {
        let npcPos: Vector4 = npc.GetWorldPosition();
        let distToPlayer: Float = Vector4.Distance(playerPos, npcPos);

        if distToPlayer <= settings.maxDistance {
          let shouldShow: Bool = false;

          if Equals(settings.displayMode, TaggedHPDisplayMode.All) {
            shouldShow = true;
          } else {
            if hasLookedNPC && npc.GetEntityID() == lookedNPC.GetEntityID() {
              shouldShow = true;
            }
          }

          if shouldShow {
            let camDist: Float = Vector4.Distance(camPos, npcPos);
            ArrayPush(validNpcs, npc);
            ArrayPush(validDists, camDist);
          }
        }
      }
      i += 1;
    }

    let validCount: Int32 = ArraySize(validNpcs);
    let a: Int32 = 0;
    while a < validCount - 1 {
      let b: Int32 = a + 1;
      while b < validCount {
        if validDists[a] < validDists[b] {
          let tmpDist: Float = validDists[a];
          validDists[a] = validDists[b];
          validDists[b] = tmpDist;

          let tmpNpc: wref<NPCPuppet> = validNpcs[a];
          validNpcs[a] = validNpcs[b];
          validNpcs[b] = tmpNpc;
        }
        b += 1;
      }
      a += 1;
    }

    i = 0;
    while i != validCount {
      let npc: wref<NPCPuppet> = validNpcs[i];
      let npcPos: Vector4 = npc.GetWorldPosition();
      let distToPlayer: Float = Vector4.Distance(playerPos, npcPos);

      let headPos: Vector4 = npcPos;
      headPos.Z += 1.85;

      let screenPos: Vector2 = this.WorldToScreen(headPos, camPos, camRight, camForward, camUp, effectiveFovDeg);
      if screenPos.X > -200.0 && screenPos.X < 2120.0 && screenPos.Y > -200.0 && screenPos.Y < 1280.0 {
        let statsID: StatsObjectID = Cast<StatsObjectID>(npc.GetEntityID());
        let hpPercent: Float = ClampF(statPools.GetStatPoolValue(statsID, gamedataStatPoolType.Health, true) / 100.0, 0.0, 1.0);

        let distScale: Float = TEHP_ComputeDistScale(distToPlayer, zoomFactor, settings.minScale, settings.maxScale);

        let scaledW: Float = settings.barBaseWidth * distScale;
        let scaledH: Float = settings.barBaseHeight * distScale;
        let innerW: Float = MaxF(scaledW - 2.0, 1.0);
        let innerH: Float = MaxF(scaledH - 2.0, 1.0);

        let entry: ref<HPBarWidgetEntry> = this.GetOrCreateBar(npc.GetEntityID());
        entry.root.SetVisible(true);
        entry.root.SetSize(new Vector2(scaledW, scaledH));
        entry.root.SetMargin(new inkMargin(screenPos.X - (scaledW * 0.5), screenPos.Y - scaledH - settings.screenOffsetY, 0.0, 0.0));

        this.m_container.ReorderChild(entry.root, ArraySize(this.m_pool) - 1);

        entry.bg.SetSize(new Vector2(scaledW, scaledH));
        entry.fill.SetTintColor(barColor);
        entry.fill.SetSize(new Vector2(innerW * hpPercent, innerH));
      }
      i += 1;
    }

    i = ArraySize(this.m_pool) - 1;
    while i >= 0 {
      if !this.m_pool[i].inUse {
        this.m_pool[i].root.SetVisible(false);
      }
      i -= 1;
    }
  }
}

@wrapMethod(PlayerPuppet)
protected cb func OnGameAttached() -> Bool {
  let result: Bool = wrappedMethod();
  let container: ref<ScriptableSystemsContainer> = GameInstance.GetScriptableSystemsContainer(this.GetGame());
  let renderSys: ref<TaggedHPRenderSystem> = container.Get(n"TaggedEnemyHPBars.TaggedHPRenderSystem") as TaggedHPRenderSystem;
  if IsDefined(renderSys) {
    renderSys.OnPlayerReady(this);
  }
  let keyListener: ref<TaggedHPKeyListener> = container.Get(n"TaggedEnemyHPBars.TaggedHPKeyListener") as TaggedHPKeyListener;
  if IsDefined(keyListener) {
    keyListener.Setup(this);
  }
  return result;
}

@wrapMethod(PlayerPuppet)
protected cb func OnDetach() -> Bool {
  let container: ref<ScriptableSystemsContainer> = GameInstance.GetScriptableSystemsContainer(this.GetGame());
  let renderSys: ref<TaggedHPRenderSystem> = container.Get(n"TaggedEnemyHPBars.TaggedHPRenderSystem") as TaggedHPRenderSystem;
  if IsDefined(renderSys) {
    renderSys.OnPlayerRemoved();
  }
  let keyListener: ref<TaggedHPKeyListener> = container.Get(n"TaggedEnemyHPBars.TaggedHPKeyListener") as TaggedHPKeyListener;
  if IsDefined(keyListener) {
    keyListener.Teardown();
  }
  return wrappedMethod();
}

@wrapMethod(CrosshairGameController_NoWeapon)
protected cb func OnPlayerAttach(playerPuppet: ref<GameObject>) -> Bool {
  let result: Bool = wrappedMethod(playerPuppet);
  let player: ref<PlayerPuppet> = playerPuppet as PlayerPuppet;
  if IsDefined(player) {
    let container: ref<ScriptableSystemsContainer> = GameInstance.GetScriptableSystemsContainer(player.GetGame());
    let renderSys: ref<TaggedHPRenderSystem> = container.Get(n"TaggedEnemyHPBars.TaggedHPRenderSystem") as TaggedHPRenderSystem;
    if IsDefined(renderSys) {
      let inkSys: ref<inkSystem> = GameInstance.GetInkSystem();
      let hudLayer: ref<inkLayerWrapper> = inkSys.GetLayer(n"inkHUDLayer");
      if IsDefined(hudLayer) {
        let virtualWin: ref<inkCompoundWidget> = hudLayer.GetVirtualWindow();
        if IsDefined(virtualWin) {
          renderSys.SetHudRoot(virtualWin);
        }
      }
    }
  }
  return result;
}
