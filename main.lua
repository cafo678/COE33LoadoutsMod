UEHelpers = require("UEHelpers")

MainMenu = nil
LuminaPanel = nil
PictoPanel = nil
ModActor = nil
ModWidget = nil
bAlreadyHooked = false

function OnLoadRequestHook(Widget)
	print("OnLoadRequestHook")
	
    local CurrentMainMenuPage = 0
    if (MainMenu ~= nil and MainMenu:IsValid()) then
        CurrentMainMenuPage = MainMenu.ActivePage
    end

    -- In Lumina Panel
    if (CurrentMainMenuPage == 6) then
        GoToPictoPanel()
    end

    -- Get Picto to equip
    ModWidget.Pictos:ForEach(
        function (Index, Element)
            if (Index == 1) then
                PictoNameSlot0 = Element:get()
            end

            if (Index == 2) then
                PictoNameSlot1 = Element:get()
            end

            if (Index == 3) then
                PictoNameSlot2 = Element:get()
            end
        end)

    -- Unequip all pictos
    PictoPanel.FocusedSlot =  PictoPanel.WBP_PictoSlot0
    PictoPanel:ProcessUnequipSlot()
    PictoPanel.FocusedSlot =  PictoPanel.WBP_PictoSlot1
    PictoPanel:ProcessUnequipSlot()
    PictoPanel.FocusedSlot =  PictoPanel.WBP_PictoSlot2
    PictoPanel:ProcessUnequipSlot()

    if (PictoPanel ~= nil and PictoPanel:IsValid()) then
        -- Iterate Pictos and equip it if correct for slot
        PictoPanel.PictosList.PictosTileView.ListItems:ForEach(
            function (Index, Element)
                local PictoViewItem = Element:get()
                local PictoName = PictoViewItem.ItemDynamicData.ItemStaticData_9_59CF465348F5D7696BDFE68CB4071486.Item_HardcodedName_90_C7F763B74AAB28EF890A66854D7D95AA

                if (PictoName == PictoNameSlot0 or PictoName == PictoNameSlot1 or PictoName == PictoNameSlot2) then
                    -- If the picto is equipped by another character we want to unequip it
                    local OwnerData = {}
                    PictoViewItem:GetOwnerData(OwnerData)
                    if (OwnerData.OwnerData:IsValid() and OwnerData.OwnerData ~= PictoPanel.CurrentCharacterData) then
                        local PictoItemInstance = {}
                        PictoViewItem.ItemUpgradeSystem:FindItemInstanceByID(PictoName, PictoItemInstance)
                        OwnerData.OwnerData:UnequipItemFromInstance(PictoItemInstance.ItemInstance)
                    end

                    if (PictoName == PictoNameSlot0) then
                        PictoPanel:ProcessEquipPicto(PictoViewItem, 0)
                    end

                    if (PictoName == PictoNameSlot1) then
                        PictoPanel:ProcessEquipPicto(PictoViewItem, 1)
                    end

                    if (PictoName == PictoNameSlot2) then
                        PictoPanel:ProcessEquipPicto(PictoViewItem, 2)
                    end
                end
            end)
    end

    GoToLuminaPanel()

    if (LuminaPanel ~= nil and LuminaPanel:IsValid()) then
        LuminaPanel:ResetLuminas()
    
        LuminaPanel.LuminasList.PassiveEffectInstances:ForEach(
            function (Index, Element)
                local PassiveEffectInstance = Element:get()
                local LuminaName = PassiveEffectInstance.PassiveEffectID

                if (ModWidget:IsLuminaContainedInSavedArray(LuminaName)) then
                    LuminaPanel.LuminasList:OnLuminaElementClicked(LuminaName)
                end
            end)

            -- Reload Character Data
            LuminaPanel.LuminasList:LoadLuminasForCharacter(LuminaPanel.CurrentCharacterData)
        end

    ModWidget:LoadFinished()
end

function GoToPictoPanel()
	print("GoToPictoPanel")

    if (LuminaPanel ~= nil and LuminaPanel:IsValid()) then
        LuminaPanel:BndEvt__WBP_GM_Luminas_Panel_GoToPictosButton_K2Node_ComponentBoundEvent_2_CommonButtonBaseClicked__DelegateSignature(LuminaPanel.GoToPictosButton)
    end
end

function GoToLuminaPanel()
	print("GoToLuminaPanel")
	
    if (PictoPanel ~= nil and PictoPanel:IsValid()) then
        PictoPanel:BndEvt__WBP_Panel_Pictos_LuminaAccessPrompt_K2Node_ComponentBoundEvent_13_OnPressed__DelegateSignature(PictoPanel.LuminaAccessPrompt)
    end
end

function SavePictos()
	print("SavePictos")
	
    if (PictoPanel ~= nil and PictoPanel:IsValid()) then
        local PictoNameOnSlot0 = PictoPanel.WBP_PictoSlot0['Picto View Item'].ItemDynamicData.ItemStaticData_9_59CF465348F5D7696BDFE68CB4071486.Item_HardcodedName_90_C7F763B74AAB28EF890A66854D7D95AA
        local PictoNameOnSlot1 = PictoPanel.WBP_PictoSlot1['Picto View Item'].ItemDynamicData.ItemStaticData_9_59CF465348F5D7696BDFE68CB4071486.Item_HardcodedName_90_C7F763B74AAB28EF890A66854D7D95AA
        local PictoNameOnSlot2 = PictoPanel.WBP_PictoSlot2['Picto View Item'].ItemDynamicData.ItemStaticData_9_59CF465348F5D7696BDFE68CB4071486.Item_HardcodedName_90_C7F763B74AAB28EF890A66854D7D95AA
    
        if (PictoPanel.WBP_PictoSlot0['Picto View Item']:IsValid()) then
            ModWidget:AddEquippedPicto(PictoNameOnSlot0)
        end

        if (PictoPanel.WBP_PictoSlot1['Picto View Item']:IsValid()) then
            ModWidget:AddEquippedPicto(PictoNameOnSlot1)
        end

        if (PictoPanel.WBP_PictoSlot2['Picto View Item']:IsValid()) then
            ModWidget:AddEquippedPicto(PictoNameOnSlot2)
        end
    end
end

function SaveLuminas()
	print("SaveLuminas")
	
    if (LuminaPanel ~= nil and LuminaPanel:IsValid()) then
        LuminaPanel.LuminasList.PassiveEffectInstances:ForEach(
            function (Index, Element)
                local PassiveEffectInstance = Element:get()
                local IsEquippedOutParam = {}
                PassiveEffectInstance:IsEquipped(IsEquippedOutParam)

                if (IsEquippedOutParam.IsEquipped) then
                    ModWidget:AddEquippedLumina(PassiveEffectInstance.PassiveEffectID)
                end
            end)
    end
end

function OnSaveRequestHook(Widget)
	print("OnSaveRequestHook")
	
    local CurrentMainMenuPage = 0
    if (MainMenu ~= nil and MainMenu:IsValid()) then
        CurrentMainMenuPage = MainMenu.ActivePage
    end

    if (ModWidget ~= nil and ModWidget:IsValid()) then
        -- In Picto Panel
        if (CurrentMainMenuPage == 4) then
            SavePictos()
            GoToLuminaPanel()
            SaveLuminas()
            ModWidget:SaveLoadout()
            return
        end

        -- In Lumina Panel
        if (CurrentMainMenuPage == 6) then
            SaveLuminas()
            GoToPictoPanel()
            SavePictos()
            ModWidget:SaveLoadout()
            return
        end
    end
end

-- Panels

function OnPanelActivated()
	print("OnPanelActivated")
	
    if (ModActor ~= nil and ModActor:IsValid() and ModWidget == nil) then
        local PC = UEHelpers.GetPlayerController()
        ModActor:SpawnWidget(PC)
        ModWidget = ModActor.Widget

        if (not bAlreadyHooked) then
            SaveRequestHookPreId, SaveRequestHookPostId =
            RegisterHook(
                "/Game/Mods/LoadoutsMod/UI/WBP_LoadoutsMod.WBP_LoadoutsMod_C:SaveRequestHook",
                OnSaveRequestHook
            ) 

            LoadRequestHookPreId, LoadRequestHookPostId =
            RegisterHook(
                "/Game/Mods/LoadoutsMod/UI/WBP_LoadoutsMod.WBP_LoadoutsMod_C:LoadRequestHook",
                OnLoadRequestHook
            ) 

            bAlreadyHooked = true
        end 
    end
end

function OnPanelDeactivated()
	print("OnPanelDeactivated")
	
    ExecuteWithDelay(50, function ()
        local CurrentMainMenuPage = 0
        if (MainMenu ~= nil and MainMenu:IsValid()) then
            CurrentMainMenuPage = MainMenu.ActivePage
        end

        if (CurrentMainMenuPage == 2) then
            if (ModActor ~= nil and ModActor:IsValid()) then     
                ModActor:RemoveWidget()
                ModWidget = nil
            end
        end
    end) 
end

-- PictoPanel

function OnPictoPanelActivated(inPictoPanel)
	print("OnPictoPanelActivated")
	
    OnPanelActivated()
end

function OnPictoPanelDeactivated(inPictoPanel)
	print("OnPictoPanelDeactivated")

    OnPanelDeactivated()
end

function OnPictoPanelCreated(inPictoPanel)
	print("OnPictoPanelCreated")
	
    PictoPanel = inPictoPanel

    PictoPanelActivatedPreId, PictoPanelActivatedPostId =
    RegisterHook(
        "/Game/UI/Widgets/InGame_Menu/Pictos_Panel/WBP_Panel_Pictos.WBP_Panel_Pictos_C:BP_OnActivated",
        OnPictoPanelActivated
    ) 
    
    PictoPanelDeactivatedPreId, PictoPanelDeactivatedPostId =
    RegisterHook(
        "/Game/UI/Widgets/InGame_Menu/Pictos_Panel/WBP_Panel_Pictos.WBP_Panel_Pictos_C:BP_OnDeactivated",
        OnPictoPanelDeactivated
    )
end

NotifyOnNewObject(
    "/Game/UI/Widgets/InGame_Menu/Pictos_Panel/WBP_Panel_Pictos.WBP_Panel_Pictos_C",
    OnPictoPanelCreated
)

-- LuminaPanel

function OnLuminaPanelActivated(inLuminaPanel)
	print("OnLuminaPanelActivated")
	
    OnPanelActivated()
end

function OnLuminaPanelDeactivated(inLuminaPanel)
	print("OnLuminaPanelDeactivated")
	
    OnPanelDeactivated()
end

function OnLuminaPanelCreated(inLuminaPanel)
	print("OnLuminaPanelCreated")

    LuminaPanel = inLuminaPanel

    LuminaPanelActivatedPreId, LuminaPanelActivatedPostId =
    RegisterHook(
        "/Game/UI/Widgets/InGame_Menu/Lumina_Panel/WBP_GM_Luminas_Panel.WBP_GM_Luminas_Panel_C:BP_OnActivated",
        OnLuminaPanelActivated
    ) 
    
    LuminaPanelDeactivatedPreId, LuminaPanelDeactivatedPostId =
    RegisterHook(
        "/Game/UI/Widgets/InGame_Menu/Lumina_Panel/WBP_GM_Luminas_Panel.WBP_GM_Luminas_Panel_C:BP_OnDeactivated",
        OnLuminaPanelDeactivated
    )
end

NotifyOnNewObject(
    "/Game/UI/Widgets/InGame_Menu/Lumina_Panel/WBP_GM_Luminas_Panel.WBP_GM_Luminas_Panel_C",
    OnLuminaPanelCreated
)

-- MainMenu

function OnMainMenuActivated(inMainMenu)
	print("OnMainMenuActivated")
end

function OnMainMenuDeactivated(inMainMenu)
	print("OnMainMenuDeactivated")
	
    MainMenu = nil
    LuminaPanel = nil
    PictoPanel = nil
    ModActor = nil
    ModWidget = nil

    bAlreadyHooked = false

    UnregisterHook(
        "/Game/UI/Widgets/InGame_Menu/WBP_GameMenu_v3.WBP_GameMenu_v3_C:BP_OnActivated", MainMenuActivatedPreId, MainMenuActivatedPostId
    )

    UnregisterHook(
        "/Game/UI/Widgets/InGame_Menu/WBP_GameMenu_v3.WBP_GameMenu_v3_C:BP_OnDeactivated", MainMenuDeactivatedPreId, MainMenuDeactivatedPostId
    )

    UnregisterHook(
        "/Game/Mods/LoadoutsMod/UI/WBP_LoadoutsMod.WBP_LoadoutsMod_C:SaveRequestHook", SaveRequestHookPreId, SaveRequestHookPostId
    )

    UnregisterHook(
        "/Game/Mods/LoadoutsMod/UI/WBP_LoadoutsMod.WBP_LoadoutsMod_C:LoadRequestHook", LoadRequestHookPreId, LoadRequestHookPostId
    )

    UnregisterHook(
        "/Game/UI/Widgets/InGame_Menu/Lumina_Panel/WBP_GM_Luminas_Panel.WBP_GM_Luminas_Panel_C:BP_OnActivated", LuminaPanelActivatedPreId, LuminaPanelActivatedPostId
    )

    UnregisterHook(
        "/Game/UI/Widgets/InGame_Menu/Lumina_Panel/WBP_GM_Luminas_Panel.WBP_GM_Luminas_Panel_C:BP_OnDeactivated", LuminaPanelDeactivatedPreId, LuminaPanelDeactivatedPostId
    )

    UnregisterHook(
        "/Game/UI/Widgets/InGame_Menu/Pictos_Panel/WBP_Panel_Pictos.WBP_Panel_Pictos_C:BP_OnActivated", PictoPanelActivatedPreId, PictoPanelActivatedPostId
    )

    UnregisterHook(
        "/Game/UI/Widgets/InGame_Menu/Pictos_Panel/WBP_Panel_Pictos.WBP_Panel_Pictos_C:BP_OnDeactivated", PictoPanelDeactivatedPreId, PictoPanelDeactivatedPostId
    )
end

function OnMainMenuCreated(inMainMenu)
	print("OnMainMenuCreated")

    local ModActorClass = StaticFindObject("/Game/Mods/LoadoutsMod/ModActor.ModActor_C")

    if (ModActorClass:IsValid()) then
        local ModActorClassName = ModActorClass:GetFullName()
    
        local ModActors = FindAllOf("ModActor_C")

        if not ModActors then
            print("No instances of ModActors were found\n")
        else
            for Index, Actor in pairs(ModActors) do
                local ActorClassName = Actor:GetClass():GetFullName()

                if (ModActorClassName == ActorClassName) then
                    ModActor = Actor
                end
            end
        end
    end

    MainMenu = inMainMenu

    MainMenuActivatedPreId, MainMenuActivatedPostId =
    RegisterHook(
        "/Game/UI/Widgets/InGame_Menu/WBP_GameMenu_v3.WBP_GameMenu_v3_C:BP_OnActivated",
        OnMainMenuActivated
    ) 
    
    MainMenuDeactivatedPreId, MainMenuDeactivatedPostId =
    RegisterHook(
        "/Game/UI/Widgets/InGame_Menu/WBP_GameMenu_v3.WBP_GameMenu_v3_C:BP_OnDeactivated",
        OnMainMenuDeactivated
    )
end

NotifyOnNewObject(
    "/Game/UI/Widgets/InGame_Menu/WBP_GameMenu_v3.WBP_GameMenu_v3_C",
    OnMainMenuCreated
)
