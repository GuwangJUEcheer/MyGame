package com.mxw.uifl.controls.char
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;
   
   public class HokageCharmColorWindow extends Sprite
   {
      
      private static var _instance:HokageCharmColorWindow;
      
      private static const WIN_WIDTH:Number = 560;
      
      private static const PADDING:Number = 12;
      
      private static const COLUMN_GAP:Number = 18;
      
      private static const SECTION_TITLE_HEIGHT:Number = 24;
      
      private static const ITEM_HEIGHT:Number = 28;
      
      private static const COLOR_COLUMNS:int = 2;
      
      private var _background:DisplayObject;
      
      private var _titleLabel:MLabel;
      
      private var _closeBtn:DisplayObject;
      
      private var _listContainer:Sprite;
      
      private var _okBtn:MButton3;
      
      private var _previewField:TextField;
      
      private var _sameColorCheckBox:MCheckBox;
      
      private var _data:Object;
      
      private var _nameCheckBoxes:Array;
      
      private var _textCheckBoxes:Array;
      
      private var _selectedNameRewardId:int = 0;
      
      private var _selectedTextRewardId:int = 0;
      
      private var _syncSameColor:Boolean = false;
      
      public function HokageCharmColorWindow()
      {
         super();
         this._nameCheckBoxes = [];
         this._textCheckBoxes = [];
         this.createChildren();
      }
      
      public static function show(param1:Object) : void
      {
         if(_instance)
         {
            _instance.destroy();
         }
         _instance = new HokageCharmColorWindow();
         _instance.setData(param1);
         PopUpMananger.centerWindow(_instance,true);
      }
      
      public static function updateIfShowing(param1:Object) : void
      {
         if(_instance && _instance.parent)
         {
            _instance.setData(param1);
         }
      }
      
      private function createChildren() : void
      {
         this._background = new FamillyPopupWindowSkin();
         this._background.width = WIN_WIDTH;
         addChild(this._background);
         this._titleLabel = BaseUtil.getLabel("魅力颜色设置");
         this._titleLabel.bold = true;
         this._titleLabel.y = 4;
         this._titleLabel.x = (WIN_WIDTH - this._titleLabel.width) / 2;
         addChild(this._titleLabel);
         this._closeBtn = new MWindowCloseBtnF();
         this._closeBtn.x = WIN_WIDTH - this._closeBtn.width - 7;
         this._closeBtn.y = 2;
         this._closeBtn.addEventListener(MouseEvent.CLICK,this.onCloseClick,false,0,true);
         addChild(this._closeBtn);
         this._listContainer = new Sprite();
         this._listContainer.x = PADDING;
         this._listContainer.y = 28;
         addChild(this._listContainer);
         this._okBtn = new MButtonF();
         this._okBtn.text = CN.COMMON_OK;
         this._okBtn.addEventListener(MouseEvent.CLICK,this.onOkClick,false,0,true);
         addChild(this._okBtn);
      }
      
      public function setData(param1:Object) : void
      {
         this._data = param1;
         this._selectedNameRewardId = this.resolveSelectedRewardId(param1 ? int(param1.selectedNameColorRewardId) : 0,this.getDefaultRewardId(param1),param1);
         this._selectedTextRewardId = this.resolveSelectedRewardId(param1 ? int(param1.selectedTextColorRewardId) : 0,this.getDefaultRewardId(param1),param1);
         this._syncSameColor = false;
         this.buildList();
      }
      
      private function buildList() : void
      {
         var _loc1_:Number = WIN_WIDTH - PADDING * 2 - COLUMN_GAP;
         var _loc2_:Number = Math.floor(_loc1_ / 2);
         var _loc3_:Sprite = new Sprite();
         var _loc4_:Sprite = new Sprite();
         var _loc5_:Number = 0;
         var _loc6_:Number = 0;
         var _loc7_:Number = 0;
         while(this._listContainer.numChildren > 0)
         {
            this._listContainer.removeChildAt(0);
         }
         this._nameCheckBoxes = [];
         this._textCheckBoxes = [];
         _loc4_.x = _loc2_ + COLUMN_GAP;
         this._listContainer.addChild(_loc3_);
         this._listContainer.addChild(_loc4_);
         _loc5_ = this.buildColorColumn(_loc3_,"角色名颜色",true,_loc2_);
         _loc6_ = this.buildColorColumn(_loc4_,"聊天内容颜色",false,_loc2_);
         _loc7_ = Math.max(_loc5_,_loc6_) + 12;
         this.buildSyncCheckBox(_loc7_);
         _loc7_ += 28;
         this.buildPreviewArea(_loc7_,WIN_WIDTH - PADDING * 2);
         _loc7_ += 104;
         this._okBtn.x = (WIN_WIDTH - this._okBtn.width) / 2;
         this._okBtn.y = this._listContainer.y + _loc7_;
         this._background.height = this._okBtn.y + this._okBtn.height + 14;
      }
      
      private function buildColorColumn(param1:Sprite, param2:String, param3:Boolean, param4:Number) : Number
      {
         var _loc5_:Number = 0;
         var _loc6_:Array = this.getChatColorOptions(this._data);
         var _loc7_:Number = 0;
         var _loc8_:TextField = this.createSectionTitle(param2);
         _loc8_.width = _loc8_.textWidth + 6;
         _loc8_.x = Math.max(0,(param4 - _loc8_.width) / 2);
         param1.addChild(_loc8_);
         _loc5_ += SECTION_TITLE_HEIGHT;
         var _loc9_:TextField = this.createTextField("灰色项为未解锁",10066329);
         _loc9_.width = param4;
         _loc9_.y = _loc5_ - 2;
         param1.addChild(_loc9_);
         _loc5_ += 20;
         if(_loc6_.length == 0)
         {
            var _loc10_:TextField = this.createTextField("暂无颜色配置",13421772);
            _loc10_.width = param4;
            _loc10_.y = _loc5_;
            param1.addChild(_loc10_);
            return _loc5_ + 24;
         }
         _loc7_ = Math.floor((param4 - 8) / COLOR_COLUMNS);
         var _loc11_:int = 0;
         while(_loc11_ < _loc6_.length)
         {
            var _loc12_:Sprite = this.createColorRow(_loc6_[_loc11_],_loc7_,param3);
            _loc12_.x = _loc11_ % COLOR_COLUMNS * _loc7_;
            _loc12_.y = _loc5_ + int(_loc11_ / COLOR_COLUMNS) * ITEM_HEIGHT;
            param1.addChild(_loc12_);
            _loc11_++;
         }
         return _loc5_ + int(Math.ceil(_loc6_.length / COLOR_COLUMNS)) * ITEM_HEIGHT;
      }
      
      private function createColorRow(param1:Object, param2:Number, param3:Boolean) : Sprite
      {
         var _loc4_:Sprite = new Sprite();
         var _loc5_:Boolean = Boolean(param1) && Boolean(param1.unlocked);
         var _loc6_:uint = param3 ? uint(param1.nameColor) : uint(param1.textColor);
         var _loc7_:String = Boolean(param1.optionName) ? String(param1.optionName) : "颜色";
         if(!_loc5_)
         {
            _loc7_ += "(未解锁)";
         }
         _loc4_.graphics.beginFill(2105376,0.55);
         _loc4_.graphics.drawRoundRect(0,2,param2 - 6,22,6,6);
         _loc4_.graphics.endFill();
         _loc4_.graphics.beginFill(_loc6_,1);
         _loc4_.graphics.drawRoundRect(4,7,12,12,4,4);
         _loc4_.graphics.endFill();
         var _loc8_:MCheckBox = new MCheckBoxF();
         _loc8_.isScale9Grid = true;
         _loc8_.text = _loc7_;
         _loc8_.x = 20;
         _loc8_.y = 2;
         _loc8_.width = param2 - 22;
         _loc8_.name = String(int(param1.rewardId));
         _loc8_.selected = param3 ? this._selectedNameRewardId == int(param1.rewardId) : this._selectedTextRewardId == int(param1.rewardId);
         if(_loc5_)
         {
            _loc8_.upTextColor = 16777215;
            _loc8_.addEventListener(MouseEvent.CLICK,param3 ? this.onNameColorClick : this.onTextColorClick,false,0,true);
         }
         else
         {
            _loc8_.upTextColor = 6710886;
            _loc8_.enabled = false;
         }
         _loc4_.addChild(_loc8_);
         if(param3)
         {
            this._nameCheckBoxes.push(_loc8_);
         }
         else
         {
            this._textCheckBoxes.push(_loc8_);
         }
         return _loc4_;
      }
      
      private function buildPreviewArea(param1:Number, param2:Number) : void
      {
         var _loc3_:TextField = this.createSectionTitle("聊天预览");
         var _loc4_:Sprite = new Sprite();
         var _loc5_:Object = this.getPreviewBaseOption();
         if(!_loc3_)
         {
            return;
         }
         _loc3_.width = _loc3_.textWidth + 6;
         _loc3_.x = Math.max(0,(param2 - _loc3_.width) / 2);
         _loc3_.y = param1;
         this._listContainer.addChild(_loc3_);
         _loc4_.y = param1 + SECTION_TITLE_HEIGHT;
         _loc4_.graphics.beginFill(1183760,0.55);
         _loc4_.graphics.lineStyle(1,6715272,0.9);
         _loc4_.graphics.drawRoundRect(0,0,param2 - 4,62,10,10);
         _loc4_.graphics.endFill();
         this._listContainer.addChild(_loc4_);
         this._previewField = new TextField();
         this._previewField.defaultTextFormat = new TextFormat(CN.COMMON_FONT,13,16777215);
         this._previewField.width = param2 - 24;
         this._previewField.height = 50;
         this._previewField.x = 12;
         this._previewField.y = _loc4_.y + 8;
         this._previewField.mouseEnabled = false;
         this._previewField.selectable = false;
         this._previewField.multiline = true;
         this._previewField.wordWrap = true;
         this._previewField.htmlText = this.buildPreviewHtml(_loc5_);
         this._listContainer.addChild(this._previewField);
      }
      
      private function buildSyncCheckBox(param1:Number) : void
      {
         this._sameColorCheckBox = new MCheckBoxF();
         this._sameColorCheckBox.isScale9Grid = true;
         this._sameColorCheckBox.text = "角色名与聊天内容使用同一颜色";
         this._sameColorCheckBox.upTextColor = 16777215;
         this._sameColorCheckBox.selected = this._syncSameColor;
         this._sameColorCheckBox.x = 0;
         this._sameColorCheckBox.y = param1;
         this._sameColorCheckBox.width = WIN_WIDTH - PADDING * 2;
         this._sameColorCheckBox.addEventListener(MouseEvent.CLICK,this.onSameColorClick,false,0,true);
         this._listContainer.addChild(this._sameColorCheckBox);
         this.refreshSyncMode();
      }
      
      private function buildPreviewHtml(param1:Object) : String
      {
         var _loc2_:Object = this.findUnlockedOptionByRewardId(this._selectedNameRewardId);
         var _loc3_:Object = this.findUnlockedOptionByRewardId(this._selectedTextRewardId);
         var _loc4_:uint = param1 ? uint(param1.prefixColor) : 16766720;
         var _loc5_:uint = _loc2_ ? uint(_loc2_.nameColor) : (param1 ? uint(param1.nameColor) : 16777215);
         var _loc6_:uint = _loc3_ ? uint(_loc3_.textColor) : (param1 ? uint(param1.textColor) : 16777215);
         var _loc7_:String = param1 ? String(param1.prefixText) : "";
         if(param1 == null)
         {
            return "<font color=\'#ffffff\'>尚未解锁魅力聊天颜色</font>";
         }
         return "<font color=\'#" + this.toColorHex(_loc4_) + "\'>" + this.escapeHtml(_loc7_) + "</font>" + "<font color=\'#" + this.toColorHex(_loc5_) + "\'>角色名</font>" + "<font color=\'#ffffff\'>：</font>" + "<font color=\'#" + this.toColorHex(_loc6_) + "\'>聊天内容预览</font>";
      }
      
      private function onNameColorClick(param1:MouseEvent) : void
      {
         var _loc2_:MCheckBox = param1.currentTarget as MCheckBox;
         this.updateCheckBoxGroup(this._nameCheckBoxes,_loc2_);
         this._selectedNameRewardId = _loc2_ ? int(_loc2_.name) : 0;
         if(this._syncSameColor)
         {
            this._selectedTextRewardId = this._selectedNameRewardId;
            this.selectRewardInGroup(this._textCheckBoxes,this._selectedTextRewardId);
         }
         this.refreshPreview();
      }
      
      private function onTextColorClick(param1:MouseEvent) : void
      {
         var _loc2_:MCheckBox = param1.currentTarget as MCheckBox;
         this.updateCheckBoxGroup(this._textCheckBoxes,_loc2_);
         this._selectedTextRewardId = _loc2_ ? int(_loc2_.name) : 0;
         if(this._syncSameColor)
         {
            this._selectedNameRewardId = this._selectedTextRewardId;
            this.selectRewardInGroup(this._nameCheckBoxes,this._selectedNameRewardId);
         }
         this.refreshPreview();
      }
      
      private function onSameColorClick(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         this._syncSameColor = Boolean(this._sameColorCheckBox) && this._sameColorCheckBox.selected;
         if(!this._syncSameColor)
         {
            this.refreshSyncMode();
            return;
         }
         _loc2_ = this._selectedNameRewardId > 0 ? this._selectedNameRewardId : this._selectedTextRewardId;
         if(_loc2_ <= 0)
         {
            _loc2_ = this.getDefaultRewardId(this._data);
         }
         this._selectedNameRewardId = _loc2_;
         this._selectedTextRewardId = _loc2_;
         this.selectRewardInGroup(this._nameCheckBoxes,_loc2_);
         this.selectRewardInGroup(this._textCheckBoxes,_loc2_);
         this.refreshSyncMode();
         this.refreshPreview();
      }
      
      private function updateCheckBoxGroup(param1:Array, param2:MCheckBox) : void
      {
         var _loc3_:int = 0;
         while(_loc3_ < param1.length)
         {
            MCheckBox(param1[_loc3_]).selected = param1[_loc3_] == param2;
            _loc3_++;
         }
      }
      
      private function selectRewardInGroup(param1:Array, param2:int) : void
      {
         var _loc3_:int = 0;
         while(_loc3_ < param1.length)
         {
            MCheckBox(param1[_loc3_]).selected = int(MCheckBox(param1[_loc3_]).name) == param2;
            _loc3_++;
         }
      }
      
      private function refreshSyncMode() : void
      {
         var _loc1_:int = 0;
         while(_loc1_ < this._textCheckBoxes.length)
         {
            if(MCheckBox(this._textCheckBoxes[_loc1_]).upTextColor != 6710886)
            {
               MCheckBox(this._textCheckBoxes[_loc1_]).enabled = true;
            }
            MCheckBox(this._textCheckBoxes[_loc1_]).alpha = 1;
            _loc1_++;
         }
      }
      
      private function refreshPreview() : void
      {
         if(this._previewField)
         {
            this._previewField.htmlText = this.buildPreviewHtml(this.getPreviewBaseOption());
         }
      }
      
      private function getPreviewBaseOption() : Object
      {
         return this.findUnlockedOptionByRewardId(this.getDefaultRewardId(this._data),this._data);
      }
      
      private function resolveSelectedRewardId(param1:int, param2:int, param3:Object) : int
      {
         var _loc4_:Object = this.findUnlockedOptionByRewardId(param1,param3);
         if(_loc4_)
         {
            return int(_loc4_.rewardId);
         }
         return param2;
      }
      
      private function findUnlockedOptionByRewardId(param1:int, param2:Object = null) : Object
      {
         var _loc3_:Array = this.getUnlockedOptions(param2 ? param2 : this._data);
         var _loc4_:Object = null;
         for each(_loc4_ in _loc3_)
         {
            if(int(_loc4_.rewardId) == param1)
            {
               return _loc4_;
            }
         }
         return null;
      }
      
      private function getUnlockedOptions(param1:Object) : Array
      {
         var _loc2_:Array = [];
         var _loc3_:Object = null;
         for each(_loc3_ in this.getChatColorOptions(param1))
         {
            if(Boolean(_loc3_) && Boolean(_loc3_.unlocked))
            {
               _loc2_.push(_loc3_);
            }
         }
         return _loc2_;
      }
      
      private function getDefaultRewardId(param1:Object) : int
      {
         var _loc2_:Array = this.getUnlockedOptions(param1);
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         if(_loc2_.length == 0)
         {
            return 0;
         }
         _loc4_ = int(_loc2_[_loc2_.length - 1].needCharm);
         for each(_loc3_ in _loc2_)
         {
            if(int(_loc3_.needCharm) == _loc4_)
            {
               _loc5_ = int(_loc3_.rewardId);
               break;
            }
         }
         return _loc5_;
      }
      
      private function getChatColorOptions(param1:Object) : Array
      {
         if(param1 && param1.hasOwnProperty("chatColorOptions") && param1.chatColorOptions is Array)
         {
            return param1.chatColorOptions as Array;
         }
         return [];
      }
      
      private function createSectionTitle(param1:String) : TextField
      {
         var _loc2_:TextField = new TextField();
         _loc2_.defaultTextFormat = new TextFormat(CN.COMMON_FONT,13,16763955,true);
         _loc2_.text = param1;
         _loc2_.height = SECTION_TITLE_HEIGHT;
         _loc2_.mouseEnabled = false;
         _loc2_.selectable = false;
         return _loc2_;
      }
      
      private function createTextField(param1:String, param2:uint) : TextField
      {
         var _loc3_:TextField = new TextField();
         _loc3_.defaultTextFormat = new TextFormat(CN.COMMON_FONT,12,param2);
         _loc3_.text = param1;
         _loc3_.height = 20;
         _loc3_.mouseEnabled = false;
         _loc3_.selectable = false;
         return _loc3_;
      }
      
      private function toColorHex(param1:uint) : String
      {
         var _loc2_:String = param1.toString(16);
         while(_loc2_.length < 6)
         {
            _loc2_ = "0" + _loc2_;
         }
         return _loc2_;
      }
      
      private function escapeHtml(param1:String) : String
      {
         if(param1 == null)
         {
            return "";
         }
         return param1.split("&").join("&amp;").split("<").join("&lt;").split(">").join("&gt;").split(" ").join("&#160;");
      }
      
      private function onOkClick(param1:MouseEvent) : void
      {
         API.client.requestHokageCollectionSetChatColor(this._selectedNameRewardId,this._selectedTextRewardId);
         this.destroy();
      }
      
      private function onCloseClick(param1:MouseEvent) : void
      {
         this.destroy();
      }
      
      public function destroy() : void
      {
         while(numChildren > 0)
         {
            removeChildAt(0);
         }
         PopUpMananger.removeWindow(this);
         if(_instance == this)
         {
            _instance = null;
         }
      }
   }
}

