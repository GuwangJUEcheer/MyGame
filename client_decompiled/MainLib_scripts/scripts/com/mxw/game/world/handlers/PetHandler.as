package com.mxw.game.world.handlers
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.gameCommon.config.SysCfg;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.common.ui.aLayer.ALayerManager;
   import com.mxw.data.item.CocoEquip;
   import com.mxw.data.item.CocoPet;
   import com.mxw.data.pet.MovePetInfo;
   import com.mxw.data.pet.PetSpawnInfo;
   import com.mxw.data.pet.PetStatItemList;
   import com.mxw.game.client.Client;
   import com.mxw.game.client.DataCenter;
   import com.mxw.game.client.PetDataManage;
   import com.mxw.game.ui.UI;
   import com.mxw.map.data.Foothold;
   import com.mxw.map.data.MapDataHelper;
   import com.mxw.roles.Character;
   import com.mxw.roles.Pet;
   import com.mxw.roles.controllers.AttackPetController;
   import com.mxw.roles.controllers.FuShenPetController;
   import com.mxw.roles.controllers.PetCommandController;
   import com.mxw.roles.data.PetAddValue;
   import com.mxw.roles.samplers.PetSampler;
   import com.mxw.skills.effects.Effect;
   import com.mxw.skills.effects.EffectInfo;
   import com.mxw.uifl.controls.equip.EquipManager;
   import com.mxw.uifl.controls.pet.PetWindow;
   import com.mxw.uifl.controls.pvp.PvpManager;
   import flash.geom.Point;
   import flash.utils.Dictionary;
   
   public class PetHandler extends AbstractHandler
   {
      
      private var _fuShenPet:Pet;
      
      private var _dicPets:Dictionary = new Dictionary();
      
      private var _petId:Number;
      
      private var _attackPet:Pet;
      
      public function PetHandler()
      {
         super();
      }
      
      public static function getInstance() : PetHandler
      {
         return InstanceManager.createSingletonInstance(PetHandler);
      }
      
      public function petPutOnEquip(param1:ItemData, param2:* = null) : void
      {
         var _loc5_:CocoPet = null;
         var _loc6_:int = 0;
         var _loc3_:Array = PetDataManage.getInstance().getList();
         var _loc4_:int = _loc3_ ? int(_loc3_.length) : 0;
         if(param2)
         {
            _loc5_ = PetDataManage.getInstance().getPetData(PetDataManage.getInstance().currentPet);
         }
         else
         {
            _loc6_ = 0;
            while(_loc6_ < _loc4_)
            {
               if(_loc3_[_loc6_].status == CocoPet.STATUS_SUMMON)
               {
                  _loc5_ = _loc3_[_loc6_];
                  break;
               }
               _loc6_++;
            }
         }
         if(_loc5_ == null)
         {
            API.ui.addNotice(param2 ? CN.PETHANDLER_FUSHEN_PROMPT_2 : CN.PETHANDLER_FUSHEN_PROMPT_3);
            return;
         }
         if(_loc5_.level < param1.reqLevel)
         {
            API.ui.addNotice(CN.PETHANDLER_FUSHEN_PROMPT_4);
            return;
         }
         if(ItemType.isItemAPetZhuangBei(param1.id))
         {
            API.client.requestPutOnEquip(_loc5_.uniqueId,param1.position);
         }
      }
      
      public function addPetFlashEffect(param1:Number) : void
      {
         var _loc2_:Pet = this._dicPets[param1];
         if(_loc2_ == null || _loc2_.isDarkSight)
         {
            return;
         }
         var _loc3_:EffectInfo = new EffectInfo("Effect_summoned",_loc2_.x,_loc2_.y,null,null,false);
         _loc3_.target = _loc2_;
         var _loc4_:Effect = new Effect(_loc3_);
         API.world.effectHandler.add(_loc4_);
      }
      
      public function fuShenPetFinished() : void
      {
         Client.getInstance().requestCallOutPet(this._petId);
      }
      
      public function addPet(param1:PetSpawnInfo) : void
      {
         this.showPet(param1);
      }
      
      public function onPetUpdateEquip(param1:int, param2:Number, param3:CocoEquip) : void
      {
         if(param1 == DataCenter.getInstance().stats.id && Boolean(param3))
         {
            PetDataManage.getInstance().updatePetEquip(param2,param3);
            if(UI.getInstance().content.petWindow)
            {
               UI.getInstance().content.petWindow.updateCurPet(param2);
            }
         }
      }
      
      public function onPetIniList(param1:int, param2:Array) : void
      {
         var _loc4_:Array = null;
         PetDataManage.curSoltNum = param1;
         PetDataManage.getInstance().initPetList(param2);
         var _loc3_:PetWindow = API.ui.content.petWindow;
         if(Boolean(param2) && param2.length > 0 && Boolean(_loc3_))
         {
            PetDataManage.getInstance().currentPet = param2[0].uniqueId;
            _loc3_.updateCurPet(param2[0].uniqueId);
         }
         if(this.attackPet)
         {
            _loc4_ = PetDataManage.getInstance().getPetActiveSkills(this.attackPet.objectId);
            UI.getInstance().content.menuPane.setPetSkill(_loc4_);
         }
      }
      
      public function showFuShenPetProgress(param1:Number) : void
      {
         if(!EquipManager.getInstance().loading)
         {
            this._petId = param1;
            EquipManager.getInstance().showLoadingBar(CN.PET_FUSHEN_NAME,this.fuShenPetFinished,1500);
         }
      }
      
      public function removePet(param1:Number, param2:Boolean = true) : void
      {
         var _loc3_:Pet = this._dicPets[param1];
         if(_loc3_)
         {
            if(API.targetHandler.curTarget == _loc3_)
            {
               API.targetHandler.curTarget = null;
            }
            if(API.targetHandler.viewTarget == _loc3_)
            {
               API.targetHandler.viewTarget = null;
            }
            if(API.targetHandler.mouseOverTarget == _loc3_)
            {
               API.targetHandler.mouseOverTarget = null;
            }
            ALayerManager.getInstance().removeChild(_loc3_);
            if(_loc3_ == API.world.globalOverTarget)
            {
               _loc3_.handleOutMe();
            }
            if(_loc3_.petSpawnInfo.charId == API.dataCenter.playerId)
            {
               if(param2)
               {
                  this._attackPet = null;
               }
               else
               {
                  this._fuShenPet = null;
               }
            }
            _loc3_.controller = null;
            _loc3_.sampler = null;
            delete this._dicPets[param1];
            _loc3_ = null;
         }
      }
      
      public function addPetMovement(param1:MovePetInfo) : void
      {
         var _loc2_:Pet = this._dicPets[param1.petUid];
         if(Boolean(_loc2_) && _loc2_.petSpawnInfo.charId != API.dataCenter.playerId && _loc2_.petSpawnInfo.charId == param1.charId)
         {
            (_loc2_.controller as PetCommandController).addMovements(param1.movements);
         }
      }
      
      public function fuShenOrHuiShouPet() : void
      {
         if(PetDataManage.getInstance().petNum == 0)
         {
            API.ui.addNotice(CN.PETHANDLER_FUSHEN_PROMPT_2);
            return;
         }
         var _loc1_:CocoPet = PetDataManage.getInstance().getCanFushenPet();
         if(_loc1_)
         {
            if(_loc1_.status == CocoPet.STATUS_NORMAL)
            {
               this.showFuShenPetProgress(_loc1_.uniqueId);
            }
            else
            {
               Client.getInstance().requestCallBackPet(_loc1_.uniqueId);
            }
         }
         else
         {
            API.ui.addNotice(CN.PETHANDLER_FUSHEN_PROMPT_1);
         }
      }
      
      public function get myPet() : Pet
      {
         return this._attackPet;
      }
      
      public function onPetUpdateName(param1:int, param2:Number, param3:String) : void
      {
         this.changePetName(param2,param3);
         var _loc4_:CocoPet = PetDataManage.getInstance().getPetData(param2);
         if(_loc4_ == null)
         {
            return;
         }
         _loc4_.name = param3;
         if(UI.getInstance().content.petWindow)
         {
            UI.getInstance().content.petWindow.updatePetProps(new PetAddValue(_loc4_));
         }
      }
      
      public function updatePet(param1:Number, param2:int, param3:String) : void
      {
         var _loc4_:Pet = this._dicPets[param1];
         if(_loc4_)
         {
            if(_loc4_.petSpawnInfo)
            {
               _loc4_.petSpawnInfo.face = param2;
            }
            _loc4_.petSprite.skin = this.resolvePetSkin(_loc4_.petSpawnInfo.charId,param2,_loc4_.petSpawnInfo.itemid);
            _loc4_.petSprite.render();
            _loc4_.showName(param3);
         }
      }
      
      public function refreshLocalPetAppearance() : void
      {
         var _loc1_:* = undefined;
         var _loc2_:Pet = null;
         for(_loc1_ in this._dicPets)
         {
            _loc2_ = this._dicPets[_loc1_];
            if(_loc2_ && _loc2_.petSpawnInfo && _loc2_.petSpawnInfo.charId == API.dataCenter.playerId)
            {
               _loc2_.petSprite.skin = this.resolvePetSkin(_loc2_.petSpawnInfo.charId,_loc2_.petSpawnInfo.face == 0 ? _loc2_.petSpawnInfo.itemid : _loc2_.petSpawnInfo.face,_loc2_.petSpawnInfo.itemid);
               _loc2_.petSprite.render();
            }
         }
      }
      
      public function set showOtherPet(param1:Boolean) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:Pet = null;
         for(_loc2_ in this._dicPets)
         {
            _loc3_ = this._dicPets[_loc2_];
            if(_loc3_)
            {
               _loc3_.setAnimationShow(param1);
            }
         }
      }
      
      public function onRemovePet(param1:int, param2:Number, param3:int) : void
      {
         var _loc4_:CocoPet = null;
         var _loc5_:Pet = null;
         var _loc6_:Character = null;
         if(param1 == API.dataCenter.playerId)
         {
            _loc4_ = PetDataManage.getInstance().getPetData(param2);
            if(!_loc4_)
            {
               return;
            }
            if(_loc4_.status == CocoPet.STATUS_SUMMON)
            {
               this.setShow(param2,CocoPet.STATUS_NORMAL,param3);
               PetDataManage.getInstance().detachPet(_loc4_);
               API.player.setAttachPetInfo(0);
               this.removePet(param2,false);
               EquipManager.getInstance().petDataChanged();
            }
            else
            {
               this.removePet(param2);
               this.setShow(param2,CocoPet.STATUS_NORMAL,param3);
               UI.getInstance().content.menuPane.setPetSkill([]);
            }
            if(UI.getInstance().content.petWindow)
            {
               UI.getInstance().content.petWindow.updateCurPet(param2);
            }
            _loc4_.position = param3;
            _loc4_.updateStatus();
         }
         else
         {
            _loc5_ = this._dicPets[param2];
            if(_loc5_)
            {
               this.removePet(param2);
            }
            else
            {
               _loc6_ = CharacterHandler.getInstance().getCharacter(param1);
               if(_loc6_)
               {
                  _loc6_.setAttachPetInfo(0);
               }
            }
         }
      }
      
      override public function tick(param1:int) : void
      {
         var _loc2_:Pet = null;
         var _loc3_:* = undefined;
         for(_loc3_ in this._dicPets)
         {
            _loc2_ = this._dicPets[_loc3_];
            _loc2_.tick(param1);
         }
      }
      
      public function onPetEvolutionResult(param1:int, param2:Number, param3:int) : void
      {
         var _loc4_:PetWindow = null;
         if(param1 == DataCenter.getInstance().stats.id)
         {
            if(param3 == 1)
            {
               API.ui.addNotice(CN.COMMON_JIN_JIE_SUCCESS_PRPMPT);
            }
            else if(param3 == 0)
            {
               API.ui.addNotice(CN.COMMON_JIN_JIE_FAIL_PRPMPT);
            }
            if(param2 == PetDataManage.getInstance().currentPet)
            {
               _loc4_ = UI.getInstance().content.petWindow;
               if(Boolean(_loc4_) && Boolean(_loc4_.petTab))
               {
                  _loc4_.petTab.layerResult(param3);
               }
            }
         }
      }
      
      public function onPetLevelUp(param1:int, param2:Number) : void
      {
      }
      
      public function petTakeOffEquip(param1:ItemData) : void
      {
         if(param1)
         {
            API.client.requestTakeOffEquip(PetDataManage.getInstance().currentPet,param1.position);
         }
      }
      
      public function onPetUpdateAllSkills(param1:int, param2:Number, param3:Array) : void
      {
         var _loc4_:PetWindow = null;
         var _loc5_:CocoPet = null;
         var _loc6_:* = undefined;
         if(param1 == DataCenter.getInstance().stats.id)
         {
            PetDataManage.getInstance().updatePetAllSkills(param2,param3);
            _loc4_ = UI.getInstance().content.petWindow;
            _loc5_ = PetDataManage.getInstance().getPetData(param2);
            if(_loc5_)
            {
               if(Boolean(_loc4_) && _loc4_.currentPet == param2)
               {
                  _loc4_.updatePetSkills(new PetAddValue(_loc5_));
               }
               _loc6_ = API.ui.content.windowMap[UIConfig.PetSkillResetWindow];
               if(_loc6_)
               {
                  _loc6_.updateCurrentPet();
               }
            }
            this.updatePetSkillMenu(param2);
         }
      }
      
      private function showPet(param1:PetSpawnInfo, param2:Boolean = true) : void
      {
         var _loc9_:Foothold = null;
         var _loc5_:Pet = null;
         var _loc6_:Pet = null;
         var _loc7_:int = 0;
         var _loc8_:Character = null;
         var _loc4_:MapDataHelper = new MapDataHelper(API.map.data);
         var _loc3_:Point = _loc4_.getPointOnFootholdBelow(new Point(param1.position.x,param1.position.y));
         _loc9_ = _loc4_.getFootholdBelow(new Point(_loc3_.x,_loc3_.y - 30));
         if(this._dicPets[param1.petUniqueId])
         {
            _loc6_ = this._dicPets[param1.petUniqueId];
            if(_loc6_.isAttackPet == param2)
            {
               _loc7_ = this.resolvePetSkin(param1.charId,param1.face == 0 ? param1.itemid : param1.face,param1.itemid);
               if(_loc6_.petSprite.skin != _loc7_)
               {
                  _loc6_.petSprite.skin = _loc7_;
                  _loc6_.petSprite.render();
               }
               if(_loc6_.petSpawnInfo.itemid != param1.itemid)
               {
                  _loc6_.showName(param1.petName);
               }
               _loc6_.petSpawnInfo = param1;
               _loc6_.isAttackPet = param2;
               _loc6_.status = param1.stance;
               _loc6_.x = _loc3_.x;
               _loc6_.y = _loc3_.y;
               if(_loc9_ != null)
               {
                  _loc6_.currFoothold = _loc9_;
               }
               else
               {
                  _loc6_.currFootholdId = param1.foothold;
               }
               _loc6_.grounded = _loc6_.currFoothold != null;
               return;
            }
            this.removePet(param1.petUniqueId,_loc6_.isAttackPet);
            _loc6_ = null;
         }
         var _loc10_:Character = CharacterHandler.getInstance().getCharacter(param1.charId);
         _loc5_ = new Pet();
         _loc5_.isAttackPet = param2;
         _loc5_.petSpawnInfo = param1;
         _loc5_.objectId = param1.petUniqueId;
         _loc5_.petSprite.skin = this.resolvePetSkin(param1.charId,param1.face == 0 ? param1.itemid : param1.face,param1.itemid);
         _loc5_.showName(param1.petName);
         _loc5_.x = _loc3_.x;
         _loc5_.y = _loc3_.y;
         if(_loc9_ != null)
         {
            _loc5_.currFoothold = _loc9_;
         }
         else
         {
            _loc5_.currFootholdId = param1.foothold;
         }
         _loc5_.grounded = _loc5_.currFoothold != null;
         _loc5_.status = param1.stance;
         if(param1.charId == API.dataCenter.playerId)
         {
            _loc5_.walkSpeedFactor = _loc10_.walkSpeedFactor;
            if(param2)
            {
               _loc5_.controller = new AttackPetController();
               this._attackPet = _loc5_;
            }
            else
            {
               _loc5_.controller = new FuShenPetController();
               this._fuShenPet = _loc5_;
            }
            this.showMyPet(!PvpManager.getInstance().isPking);
            _loc5_.sampler = new PetSampler();
         }
         else
         {
            _loc5_.controller = new PetCommandController();
         }
         _loc5_.petSprite.render();
         _loc5_.petSprite.play();
         _loc5_.setAnimationShow(!SysCfg.getInstance().hideCharAnimation);
         _loc5_.setNameShow(!SysCfg.getInstance().hideCharName);
         this._dicPets[param1.petUniqueId] = _loc5_;
         if(_loc5_)
         {
            _loc8_ = CharacterHandler.getInstance().getCharacter(param1.charId);
            if(_loc8_)
            {
               _loc5_.isDarkSight = _loc8_.isDarkSight;
            }
         }
      }
      
      public function onPetEvulutionUp(param1:CocoPet) : void
      {
         PetDataManage.getInstance().updatePet(param1);
         this.updatePet(param1.uniqueId,param1.petSkin,PetAddValue.getPetDetailName(param1));
         if(UI.getInstance().content.petWindow)
         {
            UI.getInstance().content.petWindow.updateCurPet(param1.uniqueId);
         }
         this.updatePetSkillMenu(param1.uniqueId);
      }
      
      public function onPetUpdateZhufuState(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:Object = StringTool.getItemStringObject(param1);
         var _loc5_:Object = PicTool.getItemPic(param1);
         var _loc6_:Object = {
            "skillId":param1,
            "name":StringTool.getItemString(param1),
            "remainTime":param2,
            "totalTime":param3,
            "desc":_loc4_.desc,
            "icon":_loc5_
         };
         UI.getInstance().content.buffPanel.autoRemove = true;
         UI.getInstance().content.buffPanel.addBuff(_loc6_);
      }
      
      public function showMyPet(param1:Boolean) : void
      {
         if(this._attackPet)
         {
            this._attackPet.visible = param1;
         }
         if(this._fuShenPet)
         {
            this._fuShenPet.visible = param1;
         }
      }
      
      public function get myFuShenPet() : Pet
      {
         return this._fuShenPet;
      }
      
      private function callaterUpdatePetProps(param1:CocoPet) : void
      {
         if(Boolean(param1) && Boolean(UI.getInstance().content.petWindow))
         {
            UI.getInstance().content.petWindow.updatePetProps(new PetAddValue(param1));
         }
      }
      
      public function onPetUpdateSkill(param1:int, param2:Number, param3:int, param4:int, param5:int) : void
      {
         var _loc9_:PetWindow = null;
         var _loc6_:CocoPet = PetDataManage.getInstance().getPetData(param2);
         if(_loc6_ == null)
         {
            return;
         }
         var _loc7_:int = _loc6_.skills.indexOf(param3);
         if(_loc7_ == -1)
         {
            _loc6_.skills.push(param3);
         }
         if(UI.getInstance().content.petWindow)
         {
            _loc9_ = UI.getInstance().content.petWindow;
            if(_loc9_.currentPet == param2)
            {
               _loc9_.updatePetSkills(new PetAddValue(_loc6_));
            }
         }
         var _loc8_:* = API.ui.content.windowMap[UIConfig.PetSkillResetWindow];
         if(_loc8_)
         {
            _loc8_.updateCurrentPet();
         }
         this.updatePetSkillMenu(param2);
      }
      
      public function getPet(param1:Number) : Pet
      {
         return this._dicPets[param1];
      }
      
      public function getPets(param1:int) : Array
      {
         var _loc3_:Pet = null;
         var _loc2_:Array = [];
         for each(_loc3_ in this._dicPets)
         {
            if(_loc3_.petSpawnInfo.charId == param1)
            {
               _loc2_.push(_loc3_);
            }
         }
         return _loc2_;
      }
      
      public function onPetRemoveEquip(param1:int, param2:Number, param3:int) : void
      {
         if(param1 == DataCenter.getInstance().stats.id)
         {
            PetDataManage.getInstance().deletePetEquip(param2,param3);
            if(UI.getInstance().content.petWindow)
            {
               UI.getInstance().content.petWindow.updateCurPet(param2);
            }
         }
      }
      
      public function set showOtherPetName(param1:Boolean) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:Pet = null;
         for(_loc2_ in this._dicPets)
         {
            _loc3_ = this._dicPets[_loc2_];
            if(_loc3_)
            {
               _loc3_.setNameShow(param1);
            }
         }
      }
      
      public function onResetPetSkill(param1:ItemData) : void
      {
         API.ui.content.setDOShow(UIConfig.PetSkillResetWindow,true);
         var _loc2_:* = API.ui.content.windowMap[UIConfig.PetSkillResetWindow];
         _loc2_.init(param1);
      }
      
      public function onPetUpdate(param1:CocoPet) : void
      {
         this.changePetName(param1.uniqueId,PetAddValue.getPetDetailName(param1));
         PetDataManage.getInstance().updatePet(param1);
         var _loc2_:PetWindow = API.ui.content.petWindow;
         if(_loc2_)
         {
            _loc2_.updateCurPet(param1.uniqueId);
         }
         EquipManager.getInstance().petDataChanged();
      }
      
      public function onPetEffect(param1:Number, param2:int) : void
      {
         this.addPetFlashEffect(param1);
      }
      
      public function fuShenPet() : void
      {
         var _loc1_:CocoPet = PetDataManage.getInstance().getCanFushenPet();
         if(Boolean(_loc1_) && _loc1_.status == CocoPet.STATUS_NORMAL)
         {
            this.showFuShenPetProgress(_loc1_.uniqueId);
         }
      }
      
      public function onPetUpdateStats(param1:int, param2:Number, param3:PetStatItemList) : void
      {
         var _loc4_:CocoPet = null;
         var _loc5_:int = 0;
         var _loc6_:Pet = null;
         if(param1 == API.dataCenter.playerId)
         {
            _loc4_ = PetDataManage.getInstance().getPetData(param2);
            if(_loc4_)
            {
               _loc5_ = PetDataManage.getInstance().getPetData(param2).petSkin;
               _loc4_ = PetDataManage.getInstance().updatePetStats(param2,param3);
               if(_loc4_)
               {
                  this.callaterUpdatePetProps(_loc4_);
                  if(_loc5_ != _loc4_.petSkin)
                  {
                     if(UI.getInstance().content.petWindow)
                     {
                        UI.getInstance().content.petWindow.updatePetSkin(_loc4_.petSkin,param2);
                     }
                     _loc6_ = this.getPet(param2);
                     if(_loc6_)
                     {
                        _loc6_.petSpawnInfo.face = _loc4_.petSkin;
                        _loc6_.petSprite.skin = this.resolvePetSkin(_loc6_.petSpawnInfo.charId,_loc4_.petSkin,_loc6_.petSpawnInfo.itemid);
                        _loc6_.petSprite.render();
                     }
                  }
               }
            }
         }
      }
      
      public function changePetName(param1:Number, param2:String) : void
      {
         if(this._dicPets[param1])
         {
            this._dicPets[param1].showName(param2);
         }
      }
      
      public function onAttachPet(param1:PetSpawnInfo) : void
      {
         this.setShow(param1.petUniqueId,CocoPet.STATUS_SUMMON,param1.slot);
         if(param1.charId == API.dataCenter.playerId)
         {
            PetDataManage.getInstance().attachPet(param1.petUniqueId);
         }
         this.showPet(param1,false);
         var _loc2_:Character = CharacterHandler.getInstance().getCharacter(param1.charId);
         if(_loc2_)
         {
            _loc2_.setAttachPetInfo(param1.itemid);
         }
         EquipManager.getInstance().petDataChanged();
      }
      
      private function updatePetSkillMenu(param1:Number) : void
      {
         if(Boolean(this._attackPet) && param1 == this._attackPet.petSpawnInfo.petUniqueId)
         {
            API.ui.content.menuPane.setPetSkill(PetDataManage.getInstance().getPetActiveSkills(param1));
         }
      }
      
      public function removeAll() : void
      {
         var _loc1_:* = undefined;
         for(_loc1_ in this._dicPets)
         {
            this.removePet(_loc1_);
         }
      }
      
      public function get attackPet() : Pet
      {
         return this._attackPet;
      }
      
      public function setShow(param1:Number, param2:int, param3:int) : void
      {
         PetDataManage.getInstance().setShow(param1,param2,param3);
         var _loc4_:PetWindow = UI.getInstance().content.petWindow;
         if(!_loc4_)
         {
            return;
         }
         if(_loc4_.currentPet == param1)
         {
            _loc4_.updatePetStatus(param2);
         }
         _loc4_.updateShouLanList();
         EquipManager.getInstance().petDataChanged();
      }
      
      private function resolvePetSkin(param1:int, param2:int, param3:int) : int
      {
         return param2;
      }
   }
}

