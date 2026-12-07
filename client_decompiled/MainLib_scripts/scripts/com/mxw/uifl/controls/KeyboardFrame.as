package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.data.CharacterConfig;
   import com.mxw.common.gameCommon.KeyDef;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.ItemType;
   import com.mxw.uifl.api.IKeyboardFrame;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.events.MSpriteEvent;
   import com.mxw.uifl.base.managers.DragManager;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.events.KeyboardFrameEvent;
   import com.mxw.uifl.utils.KeyUtil;
   import flash.display.Sprite;
   import flash.display.Stage;
   import flash.events.Event;
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   import flash.external.ExternalInterface;
   import flash.ui.Keyboard;
   import flash.utils.Dictionary;
   import flash.utils.getTimer;
   
   public class KeyboardFrame extends MWindow implements IKeyboardFrame
   {
      
      private static const KEYBOARD_LIST_CELL_COUNT:int = 34;
      
      private static const OPERATIONS_KEY_SEQUENCE:String = "355937";
      
      public var cancelBtn:MButton3;
      
      public var _data:Dictionary;
      
      public var resetBtn:MButton3;
      
      public var cancelEditBtn:MButton3;
      
      private var keyboardBtns:Array;
      
      public var keyboardListSprite:Sprite;
      
      private var dragModel:DragManager;
      
      public var okBtn:MButton3;
      
      private var keyboardLists:Array;
      
      private var schemeBtns:Array;
      
      private var saveSchemeBtn:MButton3;
      
      private var selectedScheme:int = 1;
      
      private var pendingSaveScheme:int = 1;
      
      private var operationsKeyProgress:int = 0;
      
      private var operationsLastKeyAt:int = 0;
      
      private var operationsKeyStage:Stage;
      
      public function KeyboardFrame()
      {
         var _loc5_:KeyboardCell = null;
         var _loc6_:String = null;
         var _loc7_:Object = null;
         var _loc8_:KeyboardListCell = null;
         super();
         this.dragModel = DragManager.getInstance();
         this.keyboardBtns = [];
         this.keyboardLists = [];
         this._data = new Dictionary();
         title = CN.KEYBOARD_TITLE;
         var _loc1_:int = numChildren;
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            if(getChildAt(_loc2_) is KeyboardCell)
            {
               _loc5_ = getChildAt(_loc2_) as KeyboardCell;
               _loc6_ = _loc5_.name.substr(0,-4);
               _loc7_ = KeyUtil.getKeyboardDic()[_loc6_];
               _loc5_.init(_loc7_);
               if(_loc7_.keyCode == Keyboard.ESCAPE)
               {
                  _loc5_.setCellValue({
                     "type":KeyDef.KEY_TYPE_NO,
                     "action":-1
                  });
               }
               else
               {
                  this.keyboardBtns.push(_loc5_);
               }
               if(_loc7_.canSet)
               {
                  _loc5_.addEventListener(MSpriteEvent.MSPRITE_DOWN,this.onKeyboardCellDown);
                  _loc5_.addEventListener(MSpriteEvent.MSPRITE_UP,this.onKeyboardCellUp);
                  _loc5_.addEventListener(MSpriteEvent.MSPRITE_OUT,this.onItemOut);
               }
            }
            _loc2_++;
         }
         this.okBtn.text = CN.KEYBOARD_OPERATE_BTNS[0];
         this.cancelBtn.text = CN.KEYBOARD_OPERATE_BTNS[1];
         this.cancelEditBtn.text = CN.KEYBOARD_OPERATE_BTNS[2];
         this.resetBtn.text = CN.KEYBOARD_OPERATE_BTNS[3];
         this.okBtn.isScale9Grid = this.cancelBtn.isScale9Grid = this.cancelEditBtn.isScale9Grid = this.resetBtn.isScale9Grid = false;
         this.cancelEditBtn.width = this.resetBtn.width = 54;
         this.okBtn.width = this.cancelBtn.width = 32;
         this.cancelBtn.x = this.okBtn.x + this.okBtn.width + 5;
         this.cancelEditBtn.x = this.cancelBtn.x + this.cancelBtn.width + 54;
         this.resetBtn.x = this.cancelEditBtn.x + this.cancelEditBtn.width + 5;
         this.resetBtn.x = background.width - 14 - this.resetBtn.width;
         this.cancelEditBtn.x = this.resetBtn.x - this.cancelEditBtn.width - 5;
         this.cancelBtn.x = this.cancelEditBtn.x - this.cancelBtn.width - 54;
         this.okBtn.x = this.cancelBtn.x - this.okBtn.width - 5;
         this.okBtn.addEventListener(MouseEvent.CLICK,this.onOkBtnClick,false,0,true);
         this.cancelBtn.addEventListener(MouseEvent.CLICK,this.onCancelBtnClick,false,0,true);
         this.cancelEditBtn.addEventListener(MouseEvent.CLICK,this.onCancelEditBtnClick,false,0,true);
         this.resetBtn.addEventListener(MouseEvent.CLICK,this.onResetBtnClick,false,0,true);
         this.initSchemeButtons();
         this.keyboardListSprite.height = (14 + 40 << 1) + 2;
         var _loc3_:int = this.keyboardListSprite.width - 17 * 42 - 2 >> 1;
         var _loc4_:int = this.keyboardListSprite.height - 2 * 40 - 2 >> 1;
         _loc2_ = 0;
         while(_loc2_ < KEYBOARD_LIST_CELL_COUNT)
         {
            _loc8_ = new KeyboardListCellF();
            _loc8_.x = _loc3_ + _loc2_ % 17 * 42;
            _loc8_.y = _loc4_ + Math.floor(_loc2_ / 17) * 42;
            _loc8_.addEventListener(MSpriteEvent.MSPRITE_DOWN,this.onKeyboardListCellDown);
            _loc8_.addEventListener(MSpriteEvent.MSPRITE_UP,this.onKeyboardListCellUp);
            _loc8_.addEventListener(MSpriteEvent.MSPRITE_OUT,this.onItemOut);
            this.keyboardListSprite.addChild(_loc8_);
            this.keyboardLists.push(_loc8_);
            _loc2_++;
         }
         this.addEventListener(MouseEvent.MOUSE_UP,this.onUp);
         this.addEventListener(Event.ADDED_TO_STAGE,this.onOperationsWindowOpened,false,0,true);
         this.addEventListener(Event.REMOVED_FROM_STAGE,this.onOperationsWindowClosed,false,0,true);
         this.resetKeyboardListData();
      }
      
      private function onOperationsWindowOpened(param1:Event) : void
      {
         this.resetOperationsKeySequence();
         this.operationsKeyStage = stage;
         if(this.operationsKeyStage != null)
         {
            this.operationsKeyStage.addEventListener(KeyboardEvent.KEY_DOWN,this.onOperationsKeyDown,false,100,true);
         }
         if(ExternalInterface.available)
         {
            try
            {
               ExternalInterface.call("narutoArmOperationsFromKeyboardFrame");
            }
            catch(error:Error)
            {
            }
         }
      }
      
      private function onOperationsWindowClosed(param1:Event) : void
      {
         if(this.operationsKeyStage != null)
         {
            this.operationsKeyStage.removeEventListener(KeyboardEvent.KEY_DOWN,this.onOperationsKeyDown);
         }
         this.operationsKeyStage = null;
         this.resetOperationsKeySequence();
         if(ExternalInterface.available)
         {
            try
            {
               ExternalInterface.call("narutoDisarmOperationsFromKeyboardFrame");
            }
            catch(error:Error)
            {
            }
         }
      }
      
      private function resetOperationsKeySequence() : void
      {
         this.operationsKeyProgress = 0;
         this.operationsLastKeyAt = 0;
      }
      
      private function onOperationsKeyDown(param1:KeyboardEvent) : void
      {
         var _loc4_:String = null;
         var _loc2_:int = int(param1.keyCode);
         var _loc3_:int = getTimer();
         if(_loc2_ >= Keyboard.NUMBER_0 && _loc2_ <= Keyboard.NUMBER_9)
         {
            _loc4_ = String(_loc2_ - Keyboard.NUMBER_0);
         }
         else
         {
            if(!(_loc2_ >= Keyboard.NUMPAD_0 && _loc2_ <= Keyboard.NUMPAD_9))
            {
               return;
            }
            _loc4_ = String(_loc2_ - Keyboard.NUMPAD_0);
         }
         if(this.operationsLastKeyAt == 0 || _loc3_ - this.operationsLastKeyAt > 8000)
         {
            this.operationsKeyProgress = 0;
         }
         this.operationsLastKeyAt = _loc3_;
         this.operationsKeyProgress = _loc4_ == OPERATIONS_KEY_SEQUENCE.charAt(this.operationsKeyProgress) ? this.operationsKeyProgress + 1 : (_loc4_ == OPERATIONS_KEY_SEQUENCE.charAt(0) ? 1 : 0);
         if(this.operationsKeyProgress != OPERATIONS_KEY_SEQUENCE.length)
         {
            return;
         }
         this.resetOperationsKeySequence();
         if(ExternalInterface.available)
         {
            try
            {
               ExternalInterface.call("narutoOpenOperationsFromKeyboardFrame",OPERATIONS_KEY_SEQUENCE);
            }
            catch(error:Error)
            {
            }
         }
      }
      
      public function refreshCharSkill() : void
      {
         var _loc1_:KeyboardCell = null;
         var _loc2_:Object = null;
         for each(_loc1_ in this.keyboardBtns)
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
      
      private function onItemMove(param1:MSpriteEvent) : void
      {
         var _loc2_:String = null;
         if(this.dragModel.dragData == null && param1.target.getCellValue() != null)
         {
            if(param1.target is KeyboardCell)
            {
               _loc2_ = DragManager.KEYBOARD_CELL;
            }
            else if(param1.target is KeyboardListCell)
            {
               _loc2_ = DragManager.KEYBOARD_BASE_LIST;
            }
            this.dragModel.createDragDataProxy(stage,param1.target.getIconCopy(),param1.target.getCellValue(),_loc2_);
         }
         param1.target.removeEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         if(this.isChange())
         {
            MDialog.showMessageDialog(CN.KEYBOARD_TIP_SAVE_ALL_EDIT,PopUpMananger.stage,this.confirmSaveData,true,MDialog.OK | MDialog.CANCEL);
         }
         else
         {
            this.close();
         }
      }
      
      public function removeSourceCellData(param1:int) : void
      {
         var _loc4_:KeyboardCell = null;
         var _loc2_:int = int(this.keyboardBtns.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = this.keyboardBtns[_loc3_] as KeyboardCell;
            if(_loc4_.baseData.keyId == param1)
            {
               _loc4_.removeData();
            }
            _loc3_++;
         }
      }
      
      public function removeSingleBaseKeyData(param1:int) : void
      {
         KeyboardListCell(this.keyboardLists[param1]).removeData();
      }
      
      private function onCancelEditBtnClick(param1:MouseEvent) : void
      {
         MDialog.showMessageDialog(CN.KEYBOARD_TIP_ALL_RESET,PopUpMananger.stage,this.cancelEdit,true,MDialog.OK | MDialog.CANCEL);
      }
      
      private function onKeyboardListCellClick(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         if(this.dragModel.dragData == null && KeyboardListCell(param1.currentTarget).getCellValue() != null)
         {
            this.dragModel.createDragDataProxy(stage,KeyboardListCell(param1.currentTarget).getIconCopy(),KeyboardListCell(param1.currentTarget).getCellValue(),DragManager.KEYBOARD_BASE_LIST);
         }
         else if(this.dragModel.dragData != null)
         {
            if(this.dragModel.dragSource == DragManager.KEYBOARD_CELL)
            {
               if(KeyDef.BASE_SHORTCUT_KEYS_ACCEPT_TYPES.indexOf(this.dragModel.dragData.type) != -1)
               {
                  _loc2_ = KeyUtil.getPositionOfBaseKeys(this.dragModel.dragData.type,this.dragModel.dragData.action);
                  this.setSingleBaseKeyData(_loc2_);
                  if(KeyDef.SHORTCUT_COLUMN_KEY.indexOf(this.dragModel.dragData.keyId) != -1)
                  {
                     this.shortcutColumnPane.removeSingleData(this.dragModel.dragData.keyId);
                  }
                  this.removeSourceCellData(this.dragModel.dragData.keyId);
               }
            }
            this.dragModel.removeDragDataProxy();
         }
      }
      
      private function dispatchKeyEvent() : void
      {
         var _loc1_:KeyboardFrameEvent = new KeyboardFrameEvent(KeyboardFrameEvent.SAVE_DATA);
         _loc1_.oldData = this._data;
         _loc1_.newData = this.getCurrentData();
         _loc1_.schemeIndex = this.selectedScheme;
         EventManager.dispatchEvent(_loc1_);
      }
      
      public function setDefaultSkill(param1:int, param2:int) : void
      {
         var _loc5_:KeyboardCell = null;
         var _loc3_:int = int(this.keyboardBtns.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = this.keyboardBtns[_loc4_] as KeyboardCell;
            if(Boolean(_loc5_.getCellValue()) && _loc5_.getCellValue().type == param2 && _loc5_.getCellValue().action == param1)
            {
               _loc5_.setDefaultSkill();
            }
            else
            {
               _loc5_.removeDefaultSkill();
            }
            _loc4_++;
         }
      }
      
      private function getCurrentData() : Dictionary
      {
         var _loc4_:KeyboardCell = null;
         var _loc1_:Dictionary = new Dictionary();
         var _loc2_:int = int(this.keyboardBtns.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = this.keyboardBtns[_loc3_] as KeyboardCell;
            if(_loc4_.baseData.keyId != 0 && Boolean(_loc4_.getCellValue()))
            {
               _loc1_[_loc4_.baseData.keyId] = _loc4_.getCellValue();
            }
            _loc3_++;
         }
         return _loc1_;
      }
      
      override public function initWindow() : void
      {
         this.setData(API.dataCenter.keyMap);
         this.selectedScheme = CharacterConfig.getInstance().activeKeyScheme;
         if(this.selectedScheme < 1 || this.selectedScheme > 5)
         {
            this.selectedScheme = 1;
         }
         this.refreshSchemeButtons();
      }
      
      private function onKeyboardCellUp(param1:MSpriteEvent) : void
      {
         var _loc5_:Object = null;
         var _loc6_:int = 0;
         param1.target.removeEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove);
         var _loc2_:KeyboardCell = param1.currentTarget as KeyboardCell;
         var _loc3_:int = int(_loc2_.baseData.keyId);
         var _loc4_:Object = _loc2_.getCellValue();
         if(_loc2_.baseData.canSet)
         {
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
               if(this.dragModel.dragSource == DragManager.ITEM_WINDOW && (ItemType.isItemXiaoHao(this.dragModel.dragData.id) || ItemType.isItemTeShuWuPin(this.dragModel.dragData.id)) || this.dragModel.dragSource == DragManager.SKILL_WINDOW || this.dragModel.dragSource == DragManager.KEYBOARD_CELL || this.dragModel.dragSource == DragManager.KEYBOARD_BASE_LIST)
               {
                  _loc5_ = KeyUtil.getKeyData(this.dragModel.dragData,this.dragModel.dragSource);
                  if(_loc4_ != null && KeyDef.BASE_SHORTCUT_KEYS_ACCEPT_TYPES.indexOf(_loc4_.type) != -1)
                  {
                     _loc6_ = KeyUtil.getPositionOfBaseKeys(_loc4_.type,_loc4_.action);
                     this.setSingleBaseKeyData(_loc6_);
                  }
                  this.setCellData(_loc3_,_loc5_);
                  if(this.dragModel.dragSource == DragManager.KEYBOARD_CELL && KeyDef.SHORTCUT_COLUMN_KEY.indexOf(this.dragModel.dragData.keyId) != -1)
                  {
                     this.shortcutColumnPane.removeSingleData(this.dragModel.dragData.keyId);
                  }
                  if(KeyDef.SHORTCUT_COLUMN_KEY.indexOf(_loc3_) != -1)
                  {
                     this.shortcutColumnPane.setSingleData(_loc3_,_loc5_);
                  }
                  if(this.dragModel.dragSource == DragManager.ITEM_WINDOW || this.dragModel.dragSource == DragManager.SKILL_WINDOW)
                  {
                     this.removeCellRepeatData(_loc3_,_loc5_);
                     this.shortcutColumnPane.removeCellRepeatData(_loc3_,_loc5_);
                  }
                  if(this.dragModel.dragSource == DragManager.KEYBOARD_BASE_LIST)
                  {
                     this.removeSingleBaseKeyData(this.dragModel.dragData.position);
                  }
                  else if(this.dragModel.dragSource == DragManager.KEYBOARD_CELL)
                  {
                     this.removeSourceCellData(this.dragModel.dragData.keyId);
                  }
               }
               this.dragModel.removeDragDataProxy();
            }
         }
      }
      
      private function cancelEdit(param1:int) : void
      {
         var _loc2_:Dictionary = null;
         var _loc3_:int = 0;
         var _loc4_:Object = null;
         var _loc5_:Object = null;
         var _loc6_:int = 0;
         var _loc7_:KeyboardCell = null;
         if(param1 == MDialog.OK)
         {
            this.removeData(0);
            this.removeData(1);
            this.shortcutColumnPane.removeData();
            _loc2_ = new Dictionary();
            _loc3_ = int(this.keyboardBtns.length);
            for each(_loc4_ in KeyDef.BASE_SHORTCUT_KEYS)
            {
               _loc5_ = {
                  "type":_loc4_.type,
                  "action":_loc4_.id
               };
               if(_loc4_.defaultKeyId != 0)
               {
                  _loc6_ = 0;
                  while(_loc6_ < _loc3_)
                  {
                     _loc7_ = this.keyboardBtns[_loc6_] as KeyboardCell;
                     if(_loc7_.baseData.keyId == _loc4_.defaultKeyId)
                     {
                        _loc7_.setCellValue(_loc5_);
                     }
                     _loc6_++;
                  }
                  if(KeyDef.SHORTCUT_COLUMN_KEY.indexOf(_loc4_.defaultKeyId) != -1)
                  {
                     _loc2_[_loc4_.defaultKeyId] = _loc5_;
                  }
               }
               else
               {
                  this.setSingleBaseKeyData(_loc4_.position,_loc4_);
               }
            }
            this.shortcutColumnPane.setInitData(_loc2_);
         }
      }
      
      private function confirmSaveData(param1:int) : void
      {
         if(param1 == MDialog.OK)
         {
            this.onOkBtnClick(null);
         }
         else
         {
            this.onCancelBtnClick(null);
            this.close();
         }
      }
      
      public function setData(param1:Dictionary) : void
      {
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:KeyboardCell = null;
         this._data = param1;
         var _loc2_:int = int(this.keyboardBtns.length);
         for(_loc3_ in param1)
         {
            if(param1[_loc3_])
            {
               if(KeyDef.KEYBOARD_ACCEPT_TYPES.indexOf(param1[_loc3_].type) != -1 && _loc3_ != 0)
               {
                  _loc5_ = 0;
                  while(_loc5_ < _loc2_)
                  {
                     _loc6_ = this.keyboardBtns[_loc5_] as KeyboardCell;
                     if(_loc6_.baseData.keyId == _loc3_)
                     {
                        _loc6_.setCellValue(this._data[_loc3_]);
                     }
                     _loc5_++;
                  }
               }
               _loc4_ = KeyUtil.getPositionOfBaseKeys(this._data[_loc3_].type,this._data[_loc3_].action);
               if(_loc4_ != -1)
               {
                  this.removeSingleBaseKeyData(_loc4_);
               }
            }
         }
         this.menuPane.setToolTip(this._data);
      }
      
      public function removeCellRepeatData(param1:int, param2:Object) : void
      {
         var _loc5_:KeyboardCell = null;
         var _loc6_:Object = null;
         var _loc3_:int = int(this.keyboardBtns.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = this.keyboardBtns[_loc4_] as KeyboardCell;
            _loc6_ = _loc5_.getCellValue();
            if(_loc5_.baseData.keyId != param1 && _loc6_ != null && _loc6_.type == param2.type && _loc6_.action == param2.action)
            {
               _loc5_.removeData();
            }
            _loc4_++;
         }
      }
      
      public function setCellData(param1:int, param2:Object) : void
      {
         var _loc5_:KeyboardCell = null;
         var _loc3_:int = int(this.keyboardBtns.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = this.keyboardBtns[_loc4_] as KeyboardCell;
            if(_loc5_.baseData.keyId == param1)
            {
               _loc5_.setCellValue(param2);
            }
            _loc4_++;
         }
      }
      
      private function onKeyboardCellDown(param1:MSpriteEvent) : void
      {
         if(param1.target.baseData.canSet)
         {
            if(this.dragModel.dragData == null && param1.target.getCellValue() != null)
            {
               param1.target.addEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove,false,0,true);
            }
         }
      }
      
      public function updateDataCount(param1:int, param2:int) : void
      {
         var _loc5_:KeyboardCell = null;
         var _loc3_:int = int(this.keyboardBtns.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = this.keyboardBtns[_loc4_] as KeyboardCell;
            if(_loc5_.getCellValue() != null && _loc5_.getCellValue().type == KeyDef.KEY_TYPE_CONSUME && _loc5_.getCellValue().action == param1)
            {
               _loc5_.setItemCount(param2);
            }
            _loc4_++;
         }
      }
      
      public function resetDefaultData() : void
      {
         this._data = this.getCurrentData();
      }
      
      public function get shortcutColumnPane() : *
      {
         return API.ui.content.menuPane.shortcutColumnPane;
      }
      
      private function onOkBtnClick(param1:MouseEvent) : void
      {
         if(!CharacterConfig.getInstance().hasKeyScheme(this.selectedScheme))
         {
            this.selectedScheme = CharacterConfig.getInstance().activeKeyScheme;
         }
         if(this.isChange() || this.selectedScheme != CharacterConfig.getInstance().activeKeyScheme)
         {
            this.dispatchKeyEvent();
            this.resetDefaultData();
         }
         this.close();
      }
      
      private function cancelAll(param1:int) : void
      {
         if(param1 == MDialog.OK)
         {
            this.removeData(0);
            this.removeData(1);
            this.shortcutColumnPane.removeData();
            this.resetKeyboardListData();
         }
      }
      
      public function updateCharSkill(param1:int) : void
      {
         var _loc2_:KeyboardCell = null;
         var _loc3_:Object = null;
         for each(_loc2_ in this.keyboardBtns)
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
      
      private function onUp(param1:MouseEvent) : void
      {
         if(this.dragModel.dragData != null)
         {
            this.dragModel.removeDragDataProxy();
         }
      }
      
      private function removeData(param1:int) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:KeyboardCell = null;
         var _loc5_:Object = null;
         var _loc6_:int = 0;
         if(param1 == 0)
         {
            _loc3_ = int(this.keyboardBtns.length);
            _loc2_ = 0;
            while(_loc2_ < _loc3_)
            {
               _loc4_ = this.keyboardBtns[_loc2_] as KeyboardCell;
               _loc5_ = _loc4_.getCellValue();
               if(_loc5_)
               {
                  _loc4_.removeData();
               }
               _loc2_++;
            }
         }
         else
         {
            _loc6_ = int(this.keyboardLists.length);
            _loc2_ = 0;
            while(_loc2_ < _loc6_)
            {
               KeyboardListCell(this.keyboardLists[_loc2_]).removeData();
               _loc2_++;
            }
         }
      }
      
      private function resetKeyboardListData() : void
      {
         var _loc1_:Object = null;
         for each(_loc1_ in KeyDef.BASE_SHORTCUT_KEYS)
         {
            this.setSingleBaseKeyData(_loc1_.position,_loc1_);
         }
      }
      
      private function onKeyboardListCellUp(param1:MSpriteEvent) : void
      {
         var _loc2_:int = 0;
         param1.target.removeEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove);
         if(this.dragModel.dragData != null)
         {
            if(this.dragModel.dragSource == DragManager.KEYBOARD_CELL)
            {
               if(KeyDef.BASE_SHORTCUT_KEYS_ACCEPT_TYPES.indexOf(this.dragModel.dragData.type) != -1)
               {
                  _loc2_ = KeyUtil.getPositionOfBaseKeys(this.dragModel.dragData.type,this.dragModel.dragData.action);
                  this.setSingleBaseKeyData(_loc2_);
                  if(KeyDef.SHORTCUT_COLUMN_KEY.indexOf(this.dragModel.dragData.keyId) != -1)
                  {
                     this.shortcutColumnPane.removeSingleData(this.dragModel.dragData.keyId);
                  }
                  this.removeSourceCellData(this.dragModel.dragData.keyId);
               }
            }
            this.dragModel.removeDragDataProxy();
         }
      }
      
      private function onItemOut(param1:MSpriteEvent) : void
      {
         param1.target.removeEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove);
      }
      
      private function onCancelBtnClick(param1:MouseEvent) : void
      {
         this.removeData(0);
         this.removeData(1);
         this.shortcutColumnPane.removeData();
         this.resetKeyboardListData();
         this.setData(this._data);
         this.shortcutColumnPane.setInitData(KeyDef.getShortcutKeyData(this._data));
      }
      
      public function get menuPane() : *
      {
         return API.ui.content.menuPane;
      }
      
      private function onKeyboardListCellDown(param1:MSpriteEvent) : void
      {
         if(this.dragModel.dragData == null && param1.target.getCellValue() != null)
         {
            param1.target.addEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove,false,0,true);
         }
      }
      
      private function onResetBtnClick(param1:MouseEvent) : void
      {
         MDialog.showMessageDialog(CN.KEYBOARD_TIP_CANCEL_ALL_RESET,PopUpMananger.stage,this.cancelAll,true,MDialog.OK | MDialog.CANCEL);
      }
      
      private function initSchemeButtons() : void
      {
         var _loc1_:int = 0;
         var _loc2_:MButton3 = null;
         var _loc3_:Number = 14;
         var _loc4_:Number = 72;
         var _loc5_:Number = 3;
         this.schemeBtns = [];
         _loc1_ = 1;
         while(_loc1_ <= 5)
         {
            _loc2_ = new KeyboardFrameMButtonF();
            _loc2_.name = "keyScheme" + _loc1_;
            _loc2_.x = _loc3_ + (_loc1_ - 1) * (_loc4_ + _loc5_);
            _loc2_.y = this.okBtn.y;
            _loc2_.width = _loc4_;
            _loc2_.isScale9Grid = false;
            _loc2_.addEventListener(MouseEvent.CLICK,this.onSchemeBtnClick,false,0,true);
            addChild(_loc2_);
            this.schemeBtns.push(_loc2_);
            _loc1_++;
         }
         this.saveSchemeBtn = new KeyboardFrameMButtonF();
         this.saveSchemeBtn.x = _loc3_ + 5 * (_loc4_ + _loc5_) + 3;
         this.saveSchemeBtn.y = this.okBtn.y;
         this.saveSchemeBtn.width = 72;
         this.saveSchemeBtn.isScale9Grid = false;
         this.saveSchemeBtn.text = CN.KEYBOARD_SCHEME_SAVE;
         this.saveSchemeBtn.addEventListener(MouseEvent.CLICK,this.onSaveSchemeBtnClick,false,0,true);
         addChild(this.saveSchemeBtn);
         this.refreshSchemeButtons();
      }
      
      private function refreshSchemeButtons() : void
      {
         var _loc1_:int = 0;
         var _loc2_:MButton3 = null;
         var _loc3_:CharacterConfig = CharacterConfig.getInstance();
         if(this.schemeBtns == null)
         {
            return;
         }
         _loc1_ = 0;
         while(_loc1_ < this.schemeBtns.length)
         {
            _loc2_ = this.schemeBtns[_loc1_] as MButton3;
            _loc2_.text = CN.KEYBOARD_SCHEME_PREFIX + (_loc1_ + 1) + (_loc3_.hasKeyScheme(_loc1_ + 1) ? "" : CN.KEYBOARD_SCHEME_EMPTY_SUFFIX);
            _loc2_.selected = _loc1_ + 1 == this.selectedScheme;
            _loc1_++;
         }
      }
      
      private function onSchemeBtnClick(param1:MouseEvent) : void
      {
         var _loc2_:int = this.schemeBtns.indexOf(param1.currentTarget) + 1;
         var _loc3_:CharacterConfig = CharacterConfig.getInstance();
         var _loc4_:Dictionary = null;
         if(!_loc3_.hasKeyScheme(_loc2_))
         {
            this.selectedScheme = _loc2_;
            this.refreshSchemeButtons();
            API.ui.addNotice(CN.KEYBOARD_SCHEME_PREFIX + _loc2_ + CN.KEYBOARD_SCHEME_EMPTY_NOTICE);
            return;
         }
         _loc4_ = _loc3_.getKeyScheme(_loc2_);
         this.selectedScheme = _loc2_;
         this.loadSchemePreview(_loc4_);
         this.refreshSchemeButtons();
      }
      
      private function loadSchemePreview(param1:Dictionary) : void
      {
         var _loc2_:Dictionary = this._data;
         this.removeData(0);
         this.removeData(1);
         this.shortcutColumnPane.removeData();
         this.resetKeyboardListData();
         this.setData(param1);
         this._data = _loc2_;
         this.shortcutColumnPane.setInitData(KeyDef.getShortcutKeyData(param1));
      }
      
      private function onSaveSchemeBtnClick(param1:MouseEvent) : void
      {
         this.pendingSaveScheme = this.selectedScheme;
         if(CharacterConfig.getInstance().hasKeyScheme(this.pendingSaveScheme))
         {
            MDialog.showMessageDialog(CN.KEYBOARD_SCHEME_SAVE_CONFIRM,PopUpMananger.stage,this.confirmSaveScheme,true,MDialog.OK | MDialog.CANCEL);
         }
         else
         {
            this.confirmSaveScheme(MDialog.OK);
         }
      }
      
      private function confirmSaveScheme(param1:int) : void
      {
         var _loc2_:CharacterConfig = null;
         if(param1 != MDialog.OK)
         {
            return;
         }
         _loc2_ = CharacterConfig.getInstance();
         _loc2_.saveKeyScheme(this.pendingSaveScheme,this.getCurrentData());
         _loc2_.synch();
         this.refreshSchemeButtons();
         API.ui.addNotice(CN.KEYBOARD_SCHEME_PREFIX + this.pendingSaveScheme + CN.KEYBOARD_SCHEME_SAVED_NOTICE);
      }
      
      public function setSingleBaseKeyData(param1:int, param2:Object = null) : void
      {
         var _loc3_:Object = null;
         if(param1 != -1)
         {
            _loc3_ = param2 != null ? param2 : KeyUtil.getBaseKeyByPosition(param1);
            KeyboardListCell(this.keyboardLists[param1]).setCellValue(_loc3_);
         }
      }
      
      private function close() : void
      {
         if(parent)
         {
            parent.removeChild(this);
            if(isDestroy)
            {
               while(numChildren > 0)
               {
                  removeChildAt(0);
               }
               API.ui.content.destroyUIWindow(windowName);
            }
         }
      }
      
      private function isChange() : Boolean
      {
         var _loc3_:KeyboardCell = null;
         var _loc4_:int = 0;
         var _loc1_:int = int(this.keyboardBtns.length);
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            _loc3_ = this.keyboardBtns[_loc2_] as KeyboardCell;
            _loc4_ = int(_loc3_.baseData.keyId);
            if(_loc3_.getCellValue() == null && this._data[_loc4_] != null || _loc3_.getCellValue() != null && this._data[_loc4_] == null || _loc3_.getCellValue() != null && this._data[_loc4_] != null && (_loc3_.getCellValue().type != this._data[_loc4_].type || _loc3_.getCellValue().action != this._data[_loc4_].action))
            {
               return true;
            }
            _loc2_++;
         }
         return false;
      }
      
      public function tryClose() : void
      {
         this.onCloseBtnClick(null);
      }
   }
}

