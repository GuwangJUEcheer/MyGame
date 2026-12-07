package com.mxw.uifl.controls.menu
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.data.skills.Job0;
   import com.mxw.common.data.skills.PetSkillConst;
   import com.mxw.common.gameCommon.KeyDef;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.item.IItem;
   import com.mxw.uifl.base.events.MSpriteEvent;
   import com.mxw.uifl.base.managers.DragManager;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.controls.GuideTipPane;
   import com.mxw.uifl.controls.KeyboardCell;
   import com.mxw.uifl.controls.KeyboardFrame;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import com.mxw.uifl.events.GuideTipPaneEvent;
   import com.mxw.uifl.events.ItemEvent;
   import com.mxw.uifl.events.ShortcutColumnEvent;
   import com.mxw.uifl.utils.KeyUtil;
   import flash.display.Sprite;
   import flash.geom.Point;
   import flash.ui.Mouse;
   import flash.utils.Dictionary;
   
   public class ShortcutColumnPane extends Sprite
   {
      
      private static const CHAR_SKILL_CELL_COUNT:int = 10;
      
      private static const PET_SKILL_CELL_COUNT:int = 5;
      
      private var guideTipPane:GuideTipPane;
      
      private var _curKeyId:int = 0;
      
      private var _emptyCells:Array;
      
      private var dragModel:DragManager;
      
      private var petSkillDic:Dictionary;
      
      private var charSkillCells:Array;
      
      private var petSkillCells:Array;
      
      public function ShortcutColumnPane()
      {
         var _loc1_:KeyboardCell = null;
         var _loc2_:Object = null;
         var _loc3_:int = 0;
         super();
         this.dragModel = DragManager.getInstance();
         this.charSkillCells = [];
         this.petSkillCells = [];
         this.petSkillDic = new Dictionary();
         _loc3_ = 0;
         while(_loc3_ < CHAR_SKILL_CELL_COUNT)
         {
            _loc1_ = getChildByName("cell" + _loc3_) as KeyboardCell;
            _loc1_.addEventListener(MSpriteEvent.MSPRITE_DOWN,this.onKeyboardCellDown);
            _loc1_.addEventListener(MSpriteEvent.MSPRITE_UP,this.onKeyboardCellUp);
            _loc1_.addEventListener(MSpriteEvent.MSPRITE_OUT,this.onItemOut);
            _loc1_.addEventListener(MSpriteEvent.MSPRITE_CLICK,this.onCharCellClick);
            _loc2_ = KeyUtil.getKeyboardCellValue(KeyDef.SHORTCUT_COLUMN_KEY[_loc3_]);
            KeyboardCell(_loc1_).init(_loc2_,KeyboardCell.SHORTCUT_COLUMN);
            this.charSkillCells.push(_loc1_);
            _loc3_++;
         }
         _loc3_ = 0;
         while(_loc3_ < PET_SKILL_CELL_COUNT)
         {
            _loc1_ = getChildByName("petCell" + _loc3_) as KeyboardCell;
            _loc1_.visible = false;
            _loc2_ = KeyUtil.getKeyboardCellValue(KeyDef.SHORTCUT_COLUMN_PET_KEY[_loc3_]);
            KeyboardCell(_loc1_).init(_loc2_,KeyboardCell.SHORTCUT_COLUMN_PET);
            this.petSkillCells.push(_loc1_);
            this.petSkillDic[_loc2_.keyCode] = _loc1_;
            _loc3_++;
         }
      }
      
      public function refreshCharSkill() : void
      {
         var _loc1_:KeyboardCell = null;
         var _loc2_:Object = null;
         for each(_loc1_ in this.charSkillCells)
         {
            if(Boolean(_loc1_.value) && _loc1_.value.type == KeyDef.KEY_TYPE_SKILL && _loc1_.value.action != 0)
            {
               _loc2_ = {
                  "type":KeyDef.KEY_TYPE_SKILL,
                  "action":_loc1_.value.action
               };
               _loc1_.setCellValue(_loc2_);
            }
         }
      }
      
      private function getCellDataByKeyId(param1:int) : Object
      {
         var _loc4_:KeyboardCell = null;
         var _loc2_:int = int(KeyDef.SHORTCUT_COLUMN_KEY.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = this.charSkillCells[_loc3_] as KeyboardCell;
            if(_loc4_.baseData.keyId == param1)
            {
               return _loc4_.getCellValue();
            }
            _loc3_++;
         }
         return null;
      }
      
      private function onItemMove(param1:MSpriteEvent) : void
      {
         if(this.dragModel.dragData == null && param1.target.getCellValue() != null)
         {
            this.dragModel.createDragDataProxy(stage,param1.target.getIconCopy(),param1.target.getCellValue(),DragManager.KEYBOARD_CELL);
         }
         param1.target.removeEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove);
      }
      
      public function setData(param1:Dictionary) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:Object = null;
         var _loc6_:Object = null;
         var _loc7_:Object = null;
         var _loc8_:int = 0;
         for(_loc7_ in param1)
         {
            if(param1[_loc7_].type == KeyDef.KEY_TYPE_NO)
            {
               _loc2_ = int(_loc7_);
               _loc3_ = this.getCellDataByKeyId(int(_loc7_));
            }
            else
            {
               _loc4_ = int(_loc7_);
               _loc5_ = this.getCellDataByKeyId(int(_loc7_));
               _loc6_ = param1[_loc7_];
            }
         }
         this.setSingleData(_loc4_,_loc6_);
         if(this.keyboardFrame)
         {
            this.keyboardFrame.setCellData(_loc4_,_loc6_);
         }
         if(_loc2_ != 0)
         {
            this.removeSingleData(_loc2_);
            if(this.keyboardFrame)
            {
               this.keyboardFrame.removeSourceCellData(_loc2_);
            }
         }
         if(Boolean(_loc6_) && (_loc6_.type == KeyDef.KEY_TYPE_SKILL || _loc6_.type == KeyDef.KEY_TYPE_CONSUME))
         {
            this.removeCellRepeatData(_loc4_,_loc6_);
            if(this.keyboardFrame)
            {
               this.keyboardFrame.removeCellRepeatData(_loc4_,_loc6_);
            }
         }
         if(_loc5_ != null && KeyDef.BASE_SHORTCUT_KEYS_ACCEPT_TYPES.indexOf(_loc5_.type) != -1)
         {
            _loc8_ = KeyUtil.getPositionOfBaseKeys(_loc5_.type,_loc5_.action);
            if(this.keyboardFrame)
            {
               this.keyboardFrame.setSingleBaseKeyData(_loc8_);
            }
         }
         if(this.keyboardFrame)
         {
            this.keyboardFrame.resetDefaultData();
         }
         API.resetFocus();
         this.setDefaultSkill(API.targetHandler.defaultSkill,KeyDef.KEY_TYPE_SKILL);
      }
      
      public function setCoolDownEffect(param1:int, param2:int, param3:int, param4:int) : void
      {
         var _loc8_:KeyboardCell = null;
         var _loc5_:Array = param1 == KeyDef.KEY_TYPE_PET_SKILL ? this.petSkillCells : this.charSkillCells;
         var _loc6_:int = int(_loc5_.length);
         var _loc7_:int = 0;
         while(_loc7_ < _loc6_)
         {
            _loc8_ = _loc5_[_loc7_] as KeyboardCell;
            if(Boolean(_loc8_.getCellValue()) && _loc8_.getCellValue().type == param1 && _loc8_.getCellValue().action == param2)
            {
               _loc8_.showCoolDown(param3,param4);
            }
            _loc7_++;
         }
      }
      
      public function setInitData(param1:Dictionary) : void
      {
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:KeyboardCell = null;
         this.removeData();
         var _loc2_:int = int(KeyDef.SHORTCUT_COLUMN_KEY.length);
         for(_loc3_ in param1)
         {
            _loc4_ = 0;
            while(_loc4_ < _loc2_)
            {
               _loc5_ = this.charSkillCells[_loc4_] as KeyboardCell;
               if(_loc5_.baseData.keyId == _loc3_)
               {
                  _loc5_.setCellValue(param1[_loc3_]);
               }
               _loc4_++;
            }
         }
      }
      
      public function removeCellRepeatData(param1:int, param2:Object) : void
      {
         var _loc5_:KeyboardCell = null;
         var _loc6_:Object = null;
         var _loc3_:int = int(this.charSkillCells.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = this.charSkillCells[_loc4_] as KeyboardCell;
            _loc6_ = _loc5_.getCellValue();
            if(_loc5_.baseData.keyId != param1 && _loc6_ != null && _loc6_.type == param2.type && _loc6_.action == param2.action)
            {
               _loc5_.removeData();
            }
            _loc4_++;
         }
      }
      
      public function setPetSkill(param1:Array) : void
      {
         var _loc2_:KeyboardCell = null;
         var _loc4_:int = 0;
         var _loc6_:Object = null;
         var _loc3_:int = int(param1.length);
         var _loc5_:int = -1;
         if(param1.length > 0)
         {
            _loc4_ = 0;
            while(_loc4_ < _loc3_ && _loc4_ < 5)
            {
               _loc2_ = getChildByName("petCell" + _loc4_) as KeyboardCell;
               _loc2_.visible = true;
               _loc2_.addEventListener(MSpriteEvent.MSPRITE_CLICK,this.__setPetDeaultSkill);
               _loc2_.setCellValue({
                  "type":KeyDef.KEY_TYPE_PET_SKILL,
                  "action":param1[_loc4_].id
               });
               _loc6_ = API.dataCenter.createPetSkillObject(param1[_loc4_].id,1);
               if(_loc6_.type == 0 && _loc5_ == -1)
               {
                  _loc5_ = int(param1[_loc4_].id);
               }
               _loc4_++;
            }
            if(_loc5_ != -1 && Boolean(API.petHandler.myPet))
            {
               API.petHandler.myPet.curSkillID = _loc5_;
               this.setDefaultSkill(_loc5_,KeyDef.KEY_TYPE_PET_SKILL);
            }
            _loc4_ = _loc3_;
            while(_loc4_ < 5)
            {
               _loc2_ = getChildByName("petCell" + _loc4_) as KeyboardCell;
               if(_loc2_.visible)
               {
                  _loc2_.visible = false;
                  _loc2_.removeEventListener(MSpriteEvent.MSPRITE_CLICK,this.__setPetDeaultSkill);
                  _loc2_.removeData();
               }
               _loc4_++;
            }
         }
         else
         {
            _loc4_ = 0;
            while(_loc4_ < PET_SKILL_CELL_COUNT)
            {
               _loc2_ = getChildByName("petCell" + _loc4_) as KeyboardCell;
               _loc2_.visible = false;
               _loc2_.removeEventListener(MSpriteEvent.MSPRITE_CLICK,this.__setPetDeaultSkill);
               _loc2_.removeData();
               _loc4_++;
            }
         }
      }
      
      public function get keyboardFrame() : *
      {
         return API.ui.content.keyboardFrame;
      }
      
      public function updateAllCharSkill() : void
      {
         var _loc1_:KeyboardCell = null;
         var _loc2_:Object = null;
         for each(_loc1_ in this.charSkillCells)
         {
            if(Boolean(_loc1_.value) && _loc1_.value.type == KeyDef.KEY_TYPE_SKILL)
            {
               _loc2_ = {
                  "type":KeyDef.KEY_TYPE_SKILL,
                  "action":_loc1_.value.action
               };
               _loc1_.setCellValue(_loc2_);
            }
         }
      }
      
      public function savePetDefaultSkill(param1:uint) : void
      {
         this.saveDefaultSkill(this.petSkillDic[param1],ShortcutColumnEvent.SET_PET_DEFAULT_SKILL);
      }
      
      public function showGuide(param1:int) : void
      {
         this.__closeGuideTipPane();
         this.guideTipPane = new GuideTipPane();
         this.guideTipPane.setDefaultTipData(param1,GuideTipPane.ARROW_DIRECTION_DOWN);
         this.guideTipPane.x = -this.guideTipPane.width + 40;
         this.guideTipPane.y = -this.guideTipPane.height + 40;
         this.guideTipPane.addEventListener(GuideTipPaneEvent.CLOSE,this.__closeGuideTipPane);
         addChild(this.guideTipPane);
      }
      
      public function setSingleData(param1:int, param2:Object) : void
      {
         var _loc5_:KeyboardCell = null;
         var _loc3_:int = int(KeyDef.SHORTCUT_COLUMN_KEY.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = this.charSkillCells[_loc4_] as KeyboardCell;
            if(_loc5_.baseData.keyId == param1)
            {
               _loc5_.setCellValue(param2);
            }
            _loc4_++;
         }
      }
      
      private function get outoSwitchSkillCells() : Array
      {
         var _loc3_:KeyboardCell = null;
         var _loc4_:Object = null;
         var _loc1_:Array = [];
         var _loc2_:int = 0;
         while(_loc2_ < this.charSkillCells.length)
         {
            _loc3_ = this.charSkillCells[_loc2_] as KeyboardCell;
            _loc4_ = _loc3_.getCellValue();
            if(_loc4_ && _loc4_.type == KeyDef.KEY_TYPE_SKILL && !Job0.isFamilySkill(_loc4_.action) && !Job0.isExpendZq(_loc4_.action))
            {
               _loc1_.push(_loc3_);
            }
            _loc2_++;
         }
         return _loc1_;
      }
      
      private function __setPetDeaultSkill(param1:MSpriteEvent) : void
      {
         this.saveDefaultSkill(param1.currentTarget as KeyboardCell,ShortcutColumnEvent.SET_PET_DEFAULT_SKILL);
         if(API.ui.content.guajiWindow)
         {
            API.ui.content.guajiWindow.setSelectedPetSkill(param1.currentTarget.value.action);
         }
      }
      
      private function onItemOut(param1:MSpriteEvent) : void
      {
         param1.target.removeEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove);
      }
      
      public function removeData() : void
      {
         var _loc3_:KeyboardCell = null;
         var _loc4_:Object = null;
         var _loc1_:int = int(this.charSkillCells.length);
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            _loc3_ = this.charSkillCells[_loc2_] as KeyboardCell;
            _loc4_ = _loc3_.getCellValue();
            if(_loc4_)
            {
               _loc3_.removeData();
            }
            _loc2_++;
         }
      }
      
      private function hasRepeatData(param1:int, param2:int) : int
      {
         var _loc5_:KeyboardCell = null;
         var _loc3_:int = int(this.charSkillCells.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = this.charSkillCells[_loc4_] as KeyboardCell;
            if(_loc5_.getCellValue() != null && _loc5_.getCellValue().type == param1 && _loc5_.getCellValue().action == param2)
            {
               return _loc5_.baseData.keyId;
            }
            _loc4_++;
         }
         return -1;
      }
      
      public function guaJiSavePetDefaultSkill(param1:int) : void
      {
         var _loc2_:KeyboardCell = null;
         for each(_loc2_ in this.petSkillCells)
         {
            if(Boolean(_loc2_.value) && _loc2_.value.action == param1)
            {
               this.saveDefaultSkill(_loc2_,ShortcutColumnEvent.SET_PET_DEFAULT_SKILL);
               return;
            }
         }
      }
      
      public function setDefaultSkill(param1:int, param2:int) : void
      {
         var _loc6_:KeyboardCell = null;
         var _loc3_:Array = param2 == KeyDef.KEY_TYPE_SKILL ? this.charSkillCells : this.petSkillCells;
         var _loc4_:int = int(_loc3_.length);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            _loc6_ = _loc3_[_loc5_] as KeyboardCell;
            if(Boolean(_loc6_.getCellValue()) && _loc6_.getCellValue().type == param2 && _loc6_.getCellValue().action == param1)
            {
               _loc6_.setDefaultSkill();
            }
            else
            {
               _loc6_.removeDefaultSkill();
            }
            _loc5_++;
         }
         if(this.keyboardFrame)
         {
            this.keyboardFrame.setDefaultSkill(param1,param2);
         }
      }
      
      private function __closeGuideTipPane(param1:GuideTipPaneEvent = null) : void
      {
         if(Boolean(this.guideTipPane) && contains(this.guideTipPane))
         {
            removeChild(this.guideTipPane);
         }
         this.guideTipPane = null;
      }
      
      public function updateCharSkill(param1:int) : void
      {
         var _loc2_:KeyboardCell = null;
         var _loc3_:Object = null;
         for each(_loc2_ in this.charSkillCells)
         {
            if(Boolean(_loc2_.value) && _loc2_.value.type == KeyDef.KEY_TYPE_SKILL && _loc2_.value.action == param1)
            {
               _loc3_ = {
                  "type":KeyDef.KEY_TYPE_SKILL,
                  "action":param1
               };
               _loc2_.setCellValue(_loc3_);
            }
         }
      }
      
      public function getEmptyCell() : Array
      {
         var _loc2_:KeyboardCell = null;
         var _loc4_:Point = null;
         if(!this._emptyCells)
         {
            this._emptyCells = [];
         }
         var _loc1_:int = int(this.charSkillCells.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc1_)
         {
            _loc2_ = this.charSkillCells[_loc3_];
            if(!_loc2_.getCellValue() && this._emptyCells.indexOf(_loc2_.baseData.keyId) == -1)
            {
               _loc4_ = new Point(0,0);
               _loc4_ = _loc2_.localToGlobal(_loc4_);
               _loc4_.x += 3;
               _loc4_.y += 3;
               this._emptyCells.push(_loc2_.baseData.keyId);
               return [_loc2_.baseData.keyId,_loc4_];
            }
            _loc3_++;
         }
         return null;
      }
      
      private function onKeyboardCellDown(param1:MSpriteEvent) : void
      {
         if(this.dragModel.dragData == null && param1.target.getCellValue() != null)
         {
            param1.target.addEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove,false,0,true);
         }
      }
      
      public function outoSwitchSkill() : void
      {
         ++this._curKeyId;
         this._curKeyId %= this.outoSwitchSkillCells.length;
         var _loc1_:KeyboardCell = this.outoSwitchSkillCells[this._curKeyId] as KeyboardCell;
         var _loc2_:Object = _loc1_.getCellValue();
         if(_loc2_ && _loc2_.type == KeyDef.KEY_TYPE_SKILL && !Job0.isFamilySkill(_loc2_.action) && !Job0.isExpendZq(_loc2_.action))
         {
            this.setCharDeaultSkill(_loc1_);
         }
      }
      
      public function dispatchDragEvent(param1:Dictionary) : void
      {
         var _loc2_:ShortcutColumnEvent = new ShortcutColumnEvent(ShortcutColumnEvent.DRAG_SHORTCUT_KEY);
         _loc2_.data = param1;
         EventManager.dispatchEvent(_loc2_);
      }
      
      private function saveDefaultSkill(param1:KeyboardCell, param2:String) : void
      {
         var currentCellKeyData:Object = null;
         var evt:ShortcutColumnEvent = null;
         var cell:KeyboardCell = param1;
         var eventName:String = param2;
         try
         {
            currentCellKeyData = cell.getCellValue();
            if(currentCellKeyData.type == KeyDef.KEY_TYPE_SKILL)
            {
               if(KuaFuManager.getInstance().isInKuaFuBattle && Boolean(currentCellKeyData) && Job0.isRangeSkill(currentCellKeyData.action))
               {
                  API.ui.addNotice(LangUtil.get("KUAFU_SKILL_PROMPT"));
                  return;
               }
            }
            else if(currentCellKeyData.type == KeyDef.KEY_TYPE_PET_SKILL)
            {
               if(KuaFuManager.getInstance().isInKuaFuBattle && Boolean(currentCellKeyData) && currentCellKeyData.action == PetSkillConst.Attack3)
               {
                  API.ui.addNotice(LangUtil.get("KUAFU_SKILL_PROMPT"));
                  return;
               }
            }
            this.__closeGuideTipPane();
            if(Boolean(currentCellKeyData) && (currentCellKeyData.type == KeyDef.KEY_TYPE_SKILL || currentCellKeyData.type == KeyDef.KEY_TYPE_PET_SKILL))
            {
               evt = new ShortcutColumnEvent(eventName);
               evt.skillId = currentCellKeyData.action;
               EventManager.dispatchEvent(evt);
            }
         }
         catch(e:Error)
         {
         }
      }
      
      private function onKeyboardCellUp(param1:MSpriteEvent) : void
      {
         var _loc5_:Object = null;
         var _loc6_:int = 0;
         var _loc7_:Dictionary = null;
         var _loc8_:int = 0;
         param1.target.removeEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove);
         var _loc2_:KeyboardCell = param1.currentTarget as KeyboardCell;
         var _loc3_:int = int(_loc2_.baseData.keyId);
         var _loc4_:Object = _loc2_.getCellValue();
         if(this.dragModel.dragData != null)
         {
            if(this.dragModel.dragSource == DragManager.KEYBOARD_CELL)
            {
               if(this.dragModel.dragData.keyId == _loc3_)
               {
                  this.dragModel.removeDragDataProxy();
                  return;
               }
            }
            if(this.dragModel.dragSource == DragManager.ITEM_WINDOW && (ItemType.isItemXiaoHao(this.dragModel.dragData.id) || ItemType.isItemTeShuWuPin(this.dragModel.dragData.id)) || this.dragModel.dragSource == DragManager.SKILL_WINDOW || this.dragModel.dragSource == DragManager.KEYBOARD_CELL || this.dragModel.dragSource == DragManager.KEYBOARD_BASE_LIST || this.dragModel.dragSource == DragManager.CONSORTCELLPANE)
            {
               _loc5_ = KeyUtil.getKeyData(this.dragModel.dragData,this.dragModel.dragSource);
               if(Boolean(_loc4_) && _loc4_.type == _loc5_.type && _loc4_.action == _loc5_.action)
               {
                  return;
               }
               if(this.dragModel.dragSource == DragManager.ITEM_WINDOW)
               {
                  Mouse.show();
                  UIConfig.isEnableMove = false;
               }
               if(Boolean(this.keyboardFrame) && Boolean(this.keyboardFrame.parent))
               {
                  if(_loc4_ != null && KeyDef.BASE_SHORTCUT_KEYS_ACCEPT_TYPES.indexOf(_loc4_.type) != -1)
                  {
                     _loc6_ = KeyUtil.getPositionOfBaseKeys(_loc4_.type,_loc4_.action);
                     this.keyboardFrame.setSingleBaseKeyData(_loc6_);
                  }
                  _loc2_.setCellValue(_loc5_);
                  this.keyboardFrame.setCellData(_loc3_,_loc5_);
                  if(this.dragModel.dragSource == DragManager.KEYBOARD_BASE_LIST)
                  {
                     this.keyboardFrame.removeSingleBaseKeyData(this.dragModel.dragData.position);
                  }
                  else if(this.dragModel.dragSource == DragManager.KEYBOARD_CELL)
                  {
                     this.removeSingleData(this.dragModel.dragData.keyId);
                     this.keyboardFrame.removeSourceCellData(this.dragModel.dragData.keyId);
                  }
               }
               else
               {
                  _loc7_ = new Dictionary();
                  if(this.dragModel.dragSource == DragManager.ITEM_WINDOW)
                  {
                     _loc7_[_loc3_] = {
                        "type":KeyDef.KEY_TYPE_CONSUME,
                        "action":this.dragModel.dragData.id
                     };
                     _loc8_ = this.hasRepeatData(KeyDef.KEY_TYPE_CONSUME,this.dragModel.dragData.id);
                     if(_loc8_ != -1)
                     {
                        _loc7_[_loc8_] = {
                           "type":KeyDef.KEY_TYPE_NO,
                           "action":this.dragModel.dragData.id
                        };
                     }
                  }
                  else if(this.dragModel.dragSource == DragManager.SKILL_WINDOW)
                  {
                     _loc7_[_loc3_] = {
                        "type":KeyDef.KEY_TYPE_SKILL,
                        "action":this.dragModel.dragData.id
                     };
                     _loc8_ = this.hasRepeatData(KeyDef.KEY_TYPE_SKILL,this.dragModel.dragData.id);
                     if(_loc8_ != -1)
                     {
                        _loc7_[_loc8_] = {
                           "type":KeyDef.KEY_TYPE_NO,
                           "action":this.dragModel.dragData.id
                        };
                     }
                  }
                  else if(this.dragModel.dragSource == DragManager.KEYBOARD_CELL)
                  {
                     _loc7_[_loc3_] = this.dragModel.dragData;
                     _loc7_[this.dragModel.dragData.keyId] = {
                        "type":KeyDef.KEY_TYPE_NO,
                        "action":this.dragModel.dragData.action
                     };
                  }
                  else if(this.dragModel.dragSource == DragManager.CONSORTCELLPANE)
                  {
                     _loc7_[_loc3_] = {
                        "type":KeyDef.KEY_TYPE_SKILL,
                        "action":this.dragModel.dragData.id
                     };
                     _loc8_ = this.hasRepeatData(KeyDef.KEY_TYPE_SKILL,this.dragModel.dragData.id);
                     if(_loc8_ != -1)
                     {
                        _loc7_[_loc8_] = {
                           "type":KeyDef.KEY_TYPE_NO,
                           "action":this.dragModel.dragData.id
                        };
                     }
                  }
                  this.dispatchDragEvent(_loc7_);
               }
            }
            if(!UIConfig.isEnableMove)
            {
               this.dragModel.removeDragDataProxy();
            }
         }
      }
      
      private function setCharDeaultSkill(param1:KeyboardCell) : void
      {
         this.saveDefaultSkill(param1,ShortcutColumnEvent.SET_DEFAULT_SKILL);
      }
      
      public function removeCharSkill(param1:int) : void
      {
         var _loc2_:KeyboardCell = null;
         var _loc3_:KeyboardFrame = null;
         var _loc4_:* = undefined;
         for each(_loc2_ in this.charSkillCells)
         {
            if(Boolean(_loc2_.value) && _loc2_.value.type == KeyDef.KEY_TYPE_SKILL && _loc2_.value.action == param1)
            {
               _loc3_ = API.ui.content.keyboardFrame as KeyboardFrame;
               if(_loc3_)
               {
                  _loc3_.setCellData(_loc2_.baseData.keyId,null);
               }
               _loc4_ = API.dataCenter.keyMap;
               delete _loc4_[_loc2_.baseData.keyId];
               _loc2_.removeData();
            }
         }
      }
      
      private function onCharCellClick(param1:MSpriteEvent) : void
      {
         var _loc4_:IItem = null;
         var _loc5_:ItemData = null;
         var _loc6_:ItemEvent = null;
         var _loc2_:KeyboardCell = param1.currentTarget as KeyboardCell;
         var _loc3_:Object = _loc2_.getCellValue();
         if(_loc3_)
         {
            if(_loc3_.type == KeyDef.KEY_TYPE_SKILL)
            {
               this.setCharDeaultSkill(_loc2_);
            }
            else if(_loc3_.type == KeyDef.KEY_TYPE_CONSUME)
            {
               _loc4_ = API.dataCenter.getFirstItemById(_loc3_.action);
               if(_loc4_)
               {
                  _loc5_ = ItemFactory.IItem2ItemData(_loc4_);
                  _loc6_ = new ItemEvent(ItemEvent.USE);
                  _loc6_.data = _loc5_;
                  EventManager.dispatchEvent(_loc6_);
               }
            }
         }
      }
      
      public function updateDataCount(param1:int, param2:int, param3:int) : void
      {
         var _loc7_:KeyboardCell = null;
         var _loc4_:Array = param1 == KeyDef.KEY_TYPE_SKILL || param1 == KeyDef.KEY_TYPE_CONSUME ? this.charSkillCells : this.petSkillCells;
         var _loc5_:int = int(_loc4_.length);
         var _loc6_:int = 0;
         while(_loc6_ < _loc5_)
         {
            _loc7_ = _loc4_[_loc6_] as KeyboardCell;
            if(_loc7_.getCellValue() != null && _loc7_.getCellValue().type == param1 && _loc7_.getCellValue().action == param2)
            {
               _loc7_.setItemCount(param3);
               if(this.keyboardFrame)
               {
                  this.keyboardFrame.updateDataCount(param2,param3);
               }
            }
            _loc6_++;
         }
      }
      
      public function removeSingleData(param1:int) : void
      {
         var _loc4_:KeyboardCell = null;
         var _loc2_:int = int(KeyDef.SHORTCUT_COLUMN_KEY.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = this.charSkillCells[_loc3_] as KeyboardCell;
            if(_loc4_.baseData.keyId == param1)
            {
               _loc4_.removeData();
            }
            _loc3_++;
         }
      }
   }
}

