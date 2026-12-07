package com.mxw.game.client
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.ItemType;
   import com.mxw.data.enums.PetStatType;
   import com.mxw.data.item.CocoEquip;
   import com.mxw.data.item.CocoPet;
   import com.mxw.data.item.IItem;
   import com.mxw.data.item.ItemList;
   import com.mxw.data.pet.PetStatItem;
   import com.mxw.data.pet.PetStatItemList;
   import com.mxw.data.skill.SkillInfo;
   import com.mxw.game.ui.UI;
   import com.mxw.roles.data.PetAddValue;
   import com.mxw.roles.mobAttack.SkillDataTool;
   
   public class PetDataManage
   {
      
      public static var curSoltNum:int = 0;
      
      public static const MAX_PET_APPITUDE:int = 4;
      
      private static var _petManage:PetDataManage = null;
      
      private var _attachPet:Number;
      
      public var currentPet:Number;
      
      public function PetDataManage()
      {
         super();
      }
      
      public static function getInstance() : PetDataManage
      {
         if(_petManage == null)
         {
            _petManage = new PetDataManage();
         }
         return _petManage;
      }
      
      public function isLevelEnough(param1:CocoPet, param2:String, param3:Boolean = true) : Boolean
      {
         if(param1 == null)
         {
            return false;
         }
         if(API.dataCenter.stats.level < param1.level)
         {
            if(param3)
            {
               API.ui.addNotice(CN.replaceString(CN.PETDATAMANAGER_NEED_LEVEL_PROMPT,param1.level,param2));
            }
            return false;
         }
         var _loc4_:int = PetAddValue.getPetCarryLevel(param1.itemId);
         if(API.dataCenter.stats.level < _loc4_)
         {
            if(param3)
            {
               API.ui.addNotice(CN.replaceString(CN.PETDATAMANAGER_NEED_LEVEL_PROMPT,_loc4_,param2));
            }
            return false;
         }
         return true;
      }
      
      public function getPetSkills(param1:Number) : Array
      {
         var _loc4_:CocoPet = null;
         var _loc2_:Array = DataCenter.getInstance().petData;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_.length)
         {
            _loc4_ = _loc2_[_loc3_];
            if(_loc4_.uniqueId == param1)
            {
               return _loc4_.skills;
            }
            _loc3_++;
         }
         return [];
      }
      
      public function detachPet(param1:CocoPet) : void
      {
         var _loc2_:PetAddValue = null;
         if(param1)
         {
            this._attachPet = -1;
            _loc2_ = new PetAddValue(param1);
            DataCenter.getInstance().addedPetAttribute.removePetAttribute(_loc2_);
            UI.getInstance().setCharacterData(DataCenter.getInstance().getDataForCharacterInfoWindow());
         }
         this.updateDataCenterEquips();
      }
      
      public function updatePetAllSkills(param1:Number, param2:Array) : void
      {
         var _loc3_:CocoPet = this.getPetData(param1);
         if(_loc3_)
         {
            _loc3_.skills = param2;
         }
      }
      
      private function deleteEquipFromDataCenter() : void
      {
         var _loc4_:IItem = null;
         var _loc1_:Array = DataCenter.getInstance().equippedItems;
         var _loc2_:* = _loc1_ ? int(_loc1_.length) : 0;
         var _loc3_:* = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = _loc1_[_loc3_];
            if(ItemType.isItemAPetZhuangBei(_loc4_.itemId))
            {
               DataCenter.getInstance().equippedItems.splice(_loc3_,1);
               _loc3_--;
               _loc2_--;
            }
            _loc3_++;
         }
      }
      
      public function getList() : Array
      {
         var _loc4_:CocoPet = null;
         var _loc5_:int = 0;
         var _loc1_:Array = [].concat(DataCenter.getInstance().petData);
         var _loc2_:int = int(_loc1_.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = _loc1_[_loc3_];
            _loc5_ = PetAddValue.getPetJieValue(_loc4_.itemId) * 1000 + _loc4_.aptitude * 200 + _loc4_.level;
            _loc5_ = _loc5_ + (_loc4_.potentialTotalApAtk + _loc4_.potentialTotalApDef + _loc4_.potentialTotalApDex + _loc4_.potentialTotalApStr);
            _loc4_.order = _loc5_;
            _loc3_++;
         }
         _loc1_.sortOn("order",Array.DESCENDING | Array.NUMERIC);
         return _loc1_;
      }
      
      public function updatePet(param1:CocoPet) : void
      {
         var _loc4_:CocoPet = null;
         var _loc2_:Array = DataCenter.getInstance().petData;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_.length)
         {
            _loc4_ = _loc2_[_loc3_];
            if(_loc4_.uniqueId == param1.uniqueId)
            {
               _loc2_[_loc3_] = param1;
               break;
            }
            _loc3_++;
         }
      }
      
      public function getCanFushenPet(param1:Boolean = false) : CocoPet
      {
         var _loc5_:CocoPet = null;
         var _loc2_:Array = PetDataManage.getInstance().getList();
         var _loc3_:int = int(_loc2_.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = _loc2_[_loc4_];
            if(_loc5_.status == CocoPet.STATUS_SUMMON)
            {
               return _loc5_;
            }
            _loc4_++;
         }
         _loc4_ = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = _loc2_[_loc4_];
            if(_loc5_.status == CocoPet.STATUS_NORMAL && this.isLevelEnough(_loc5_,CN.PETWINDOW_XIEDAI,param1))
            {
               return _loc5_;
            }
            _loc4_++;
         }
         return null;
      }
      
      public function attachPet(param1:Number) : void
      {
         var _loc2_:CocoPet = this.getPetData(param1);
         this._attachPet = param1;
         var _loc3_:PetAddValue = new PetAddValue(_loc2_);
         if(_loc2_)
         {
            DataCenter.getInstance().addedPetAttribute.addPetAttribute(_loc3_);
            UI.getInstance().setCharacterData(DataCenter.getInstance().getDataForCharacterInfoWindow());
         }
         this.updateDataCenterEquips();
      }
      
      public function deletePetEquip(param1:Number, param2:int) : void
      {
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:CocoEquip = null;
         var _loc3_:CocoPet = this.getPetData(param1);
         if(_loc3_)
         {
            _loc4_ = _loc3_.equips ? int(_loc3_.equips.length) : 0;
            _loc5_ = 0;
            while(_loc5_ < _loc4_)
            {
               _loc6_ = _loc3_.equips[_loc5_];
               if(_loc6_.position == param2)
               {
                  _loc3_.equips.splice(_loc5_,1);
                  break;
               }
               _loc5_++;
            }
         }
         this.updateDataCenterEquips();
      }
      
      public function delPet(param1:Number) : void
      {
         var _loc4_:CocoPet = null;
         var _loc2_:Array = DataCenter.getInstance().petData;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_.length)
         {
            _loc4_ = _loc2_[_loc3_];
            if(_loc4_.uniqueId == param1)
            {
               DataCenter.getInstance().petData.splice(_loc3_,1);
               break;
            }
            _loc3_++;
         }
         this.updateDataCenterEquips();
         this.updateSuiShenPetView();
      }
      
      public function getAttachPet() : CocoPet
      {
         return this.getPetData(this._attachPet);
      }
      
      public function get petNum() : int
      {
         return DataCenter.getInstance().petData ? int(DataCenter.getInstance().petData.length) : 0;
      }
      
      private function updateSuiShenPetView() : void
      {
         if(API.ui.content.suiShenPet)
         {
            API.ui.content.suiShenPet.setData();
         }
         if(API.ui.content.myStallWindow)
         {
            API.ui.content.myStallWindow.updatePetData();
         }
      }
      
      public function updatePetStats(param1:Number, param2:PetStatItemList) : CocoPet
      {
         var _loc4_:PetStatItem = null;
         var _loc3_:CocoPet = this.getPetData(param1);
         if(_loc3_)
         {
            for each(_loc4_ in param2)
            {
               _loc3_[PetStatType.petAttr[_loc4_.type]] = _loc4_.value;
            }
         }
         return _loc3_;
      }
      
      private function updateDataCenterEquips() : void
      {
         var _loc4_:CocoPet = null;
         var _loc5_:Array = null;
         var _loc6_:ItemList = null;
         var _loc7_:int = 0;
         this.deleteEquipFromDataCenter();
         var _loc1_:Array = DataCenter.getInstance().petData;
         var _loc2_:int = _loc1_ ? int(_loc1_.length) : 0;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = _loc1_[_loc3_];
            if(_loc4_.status == CocoPet.STATUS_SUMMON)
            {
               _loc5_ = _loc4_.equips ? _loc4_.equips : [];
               _loc6_ = DataCenter.getInstance().equippedItems ? DataCenter.getInstance().equippedItems : new ItemList();
               _loc7_ = 0;
               while(_loc7_ < _loc5_.length)
               {
                  _loc6_.push(_loc5_[_loc7_]);
                  _loc7_++;
               }
               DataCenter.getInstance().equippedItems = _loc6_;
               break;
            }
            _loc3_++;
         }
      }
      
      public function initPetList(param1:Array) : void
      {
         API.dataCenter.petData = param1;
         this.updateDataCenterEquips();
         this.updateSuiShenPetView();
      }
      
      public function getPetActiveSkills(param1:Number) : Array
      {
         var _loc4_:SkillInfo = null;
         var _loc2_:Array = this.getPetSkills(param1);
         var _loc3_:Array = [];
         for each(_loc4_ in _loc2_)
         {
            if(SkillDataTool.getPetSkillType(_loc4_.id) == 0)
            {
               _loc3_.push(_loc4_);
            }
         }
         return _loc3_;
      }
      
      public function getPetData(param1:Number) : CocoPet
      {
         var _loc4_:CocoPet = null;
         var _loc2_:Array = DataCenter.getInstance().petData;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_.length)
         {
            _loc4_ = _loc2_[_loc3_];
            if(_loc4_.uniqueId == param1)
            {
               return _loc4_;
            }
            _loc3_++;
         }
         return null;
      }
      
      public function updatePetEquip(param1:Number, param2:CocoEquip) : void
      {
         var _loc4_:int = 0;
         var _loc5_:Boolean = false;
         var _loc6_:int = 0;
         var _loc7_:CocoEquip = null;
         var _loc3_:CocoPet = this.getPetData(param1);
         if(_loc3_)
         {
            if(_loc3_.equips == null)
            {
               _loc3_.equips = new Array();
            }
            _loc4_ = _loc3_.equips ? int(_loc3_.equips.length) : 0;
            _loc5_ = false;
            _loc6_ = 0;
            while(_loc6_ < _loc4_)
            {
               _loc7_ = _loc3_.equips[_loc6_];
               if(_loc7_.position == param2.position)
               {
                  _loc3_.equips[_loc6_] = param2;
                  _loc5_ = true;
                  break;
               }
               _loc6_++;
            }
            if(!_loc5_)
            {
               _loc3_.equips.push(param2);
            }
            this.updateDataCenterEquips();
         }
      }
      
      public function addPet(param1:CocoPet) : void
      {
         var _loc2_:Array = DataCenter.getInstance().petData;
         _loc2_.push(param1);
         this.updateSuiShenPetView();
      }
      
      public function setShow(param1:Number, param2:int, param3:int) : void
      {
         var _loc6_:CocoPet = null;
         var _loc4_:Array = DataCenter.getInstance().petData;
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc6_ = _loc4_[_loc5_];
            if(_loc6_.uniqueId == param1)
            {
               _loc6_.position = param3;
               _loc6_.status = param2;
               break;
            }
            _loc5_++;
         }
      }
   }
}

