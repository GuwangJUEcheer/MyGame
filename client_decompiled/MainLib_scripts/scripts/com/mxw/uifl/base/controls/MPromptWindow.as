package com.mxw.uifl.base.controls
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.JobTool;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.roles.avatar.PortraitHead;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import com.mxw.uifl.controls.equip.ItemCaiLiaoBox;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextFormat;
   
   public class MPromptWindow extends UIWindow
   {
      
      public var cancelBtn:MButton3;
      
      private var _data:Object;
      
      private var _okFun:Function;
      
      public var viewPlayerBtn:MButton3;
      
      private var _textArea1:TextArea2;
      
      private var _textArea2:TextArea2;
      
      private var _textArea:TextArea2;
      
      private var _viewType:int = 0;
      
      public var okBtn:MButton3;
      
      private var _cancelFun:Function;
      
      private var _caiLiaoBox:ItemCaiLiaoBox;
      
      public function MPromptWindow(param1:Number = 264, param2:Number = 215)
      {
         super(param1,param2,true);
      }
      
      public static function popupTextWindow(param1:String, param2:String, param3:String, param4:String, param5:Function, param6:String = "", param7:String = "", param8:Function = null) : MPromptWindow
      {
         var _loc9_:MPromptWindow = new MPromptWindow(294);
         _loc9_.title = param4;
         if(param6)
         {
            _loc9_.okBtn.text = param6;
         }
         if(param7)
         {
            _loc9_.cancelBtn.text = param7;
         }
         _loc9_._okFun = param5;
         _loc9_._cancelFun = param8;
         _loc9_.createTextWindow(param1,param2,param3);
         PopUpMananger.centerWindow(_loc9_,true);
         return _loc9_;
      }
      
      private static function getFindEnemyItemData() : ItemData
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"FindEnemy");
         return ItemFactory.createSingleItem(_loc1_.itemid);
      }
      
      public static function popupHasIconWindow(param1:String, param2:String, param3:String, param4:int, param5:String, param6:Function, param7:Function = null) : MPromptWindow
      {
         var _loc8_:MPromptWindow = null;
         _loc8_ = new MPromptWindow();
         _loc8_.title = param5;
         _loc8_._okFun = param6;
         _loc8_._cancelFun = param7;
         _loc8_.createHasIconWindow(param1,param2,param3,param4);
         PopUpMananger.centerWindow(_loc8_,true);
         return _loc8_;
      }
      
      public static function popupDaTanPlayerWindow(param1:Object, param2:Function, param3:Function = null) : MPromptWindow
      {
         var _loc4_:String = null;
         var _loc5_:MPromptWindow = null;
         _loc4_ = CN.replaceString(LangUtil.get("DATAN_PROMPT_3"),getFindEnemyString());
         _loc5_ = new MPromptWindow(294);
         _loc5_.title = LangUtil.get("DATAN_WINDOW_TITLE");
         _loc5_.okBtn.text = LangUtil.get("DATAN_BUTTON_NAME");
         _loc5_._okFun = param2;
         _loc5_._cancelFun = param3;
         _loc5_.createDaTanPlayerWindow(_loc4_,"",param1);
         PopUpMananger.centerWindow(_loc5_,false);
         return _loc5_;
      }
      
      private static function getFindEnemyString() : String
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"FindEnemy");
         return StringTool.getItemString(_loc1_.itemid);
      }
      
      public static function popupHasPlayerInfoWindow(param1:String, param2:Object, param3:String, param4:Function, param5:String = "", param6:String = "", param7:Function = null) : MPromptWindow
      {
         var _loc8_:MPromptWindow = new MPromptWindow();
         _loc8_.title = param3;
         if(param5)
         {
            _loc8_.okBtn.text = param5;
         }
         if(param6)
         {
            _loc8_.cancelBtn.text = param6;
         }
         _loc8_._okFun = param4;
         _loc8_._cancelFun = param7;
         _loc8_.createHasPlayerInfoWindow(param1,param2);
         PopUpMananger.centerWindow(_loc8_,false);
         return _loc8_;
      }
      
      public static function popupStudyPetSkillWindow(param1:int, param2:Function, param3:Function = null) : MPromptWindow
      {
         var _loc4_:String = LangUtil.get("STUDYPETSKILL_TEXT_1");
         var _loc5_:String = LangUtil.get("STUDYPETSKILL_TEXT_2");
         var _loc6_:String = LangUtil.get("STUDYPETSKILL_TEXT_3");
         var _loc7_:String = LangUtil.get("STUDYPETSKILL_TEXT_4");
         return popupHasIconWindow(_loc4_,_loc5_,_loc6_,param1,_loc7_,param2,param3);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         PopUpMananger.removeWindow(this);
         EventManager.removeEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDataChanged);
      }
      
      private function okHandler(param1:MouseEvent) : void
      {
         if(this._okFun != null)
         {
            if(this._data == null)
            {
               this._okFun();
            }
            else
            {
               this._okFun(this._data);
            }
         }
         if(this._viewType != 1)
         {
            this.onCloseBtnClick(null);
         }
      }
      
      override protected function onremoveFromStage(param1:Event) : void
      {
         super.onremoveFromStage(param1);
         while(numChildren > 0)
         {
            removeChildAt(0);
         }
      }
      
      private function itemDataChanged(param1:Event) : void
      {
         this._caiLiaoBox.itemCell.label = this._caiLiaoBox.count + "";
         this._caiLiaoBox.hasItem();
      }
      
      private function createHasPlayerInfoWindow(param1:String, param2:Object) : void
      {
         var _loc3_:Sprite = null;
         var _loc10_:PortraitHead = null;
         this._data = param2;
         this.viewPlayerBtn = new MButtonF();
         this.viewPlayerBtn.isScale9Grid = true;
         this.viewPlayerBtn.text = LangUtil.get("TROOP_SHOW_CHAR_INFO_BTN");
         addChild(this.viewPlayerBtn);
         this.viewPlayerBtn.addEventListener(MouseEvent.CLICK,this.viewPlayHandler,false,0,true);
         _loc3_ = new MGrid_background();
         _loc3_.x = _contentBg.x + UIConfig.CONTENT_GAP;
         _loc3_.y = _contentBg.y + UIConfig.CONTENT_GAP;
         if(this._data.hasOwnProperty("face") && this._data.face > 0)
         {
            _loc10_ = new PortraitHead(true,40,40,PortraitHead.TYPE_CHAR);
            _loc10_.skin = this._data.face;
            _loc10_.x = _loc10_.y = 20;
            _loc3_.addChild(_loc10_);
         }
         addChild(_loc3_);
         var _loc4_:MGlowLabel = new MGlowLabel();
         _loc4_.color = UIConfig.UI_BLUE;
         _loc4_.setPosition(_loc3_.x + 46,_loc3_.y);
         _loc4_.text = this._data.playerName;
         addChild(_loc4_);
         var _loc5_:TextArea2 = new TextArea2();
         _loc5_.width = 48;
         _loc5_.hasGlow = true;
         _loc5_.adjustContent = true;
         var _loc6_:TextFormat = _loc5_.textFormat;
         _loc6_.leading = 4;
         _loc5_.textFormat = _loc6_;
         _loc5_.setPosition(_width - 62,_loc3_.y);
         addChild(_loc5_);
         _loc5_.text = this._data.level + LangUtil.get("COMMON_JI") + "\r" + JobTool.getJobName(this._data.job);
         var _loc7_:MGlowLabel = new MGlowLabel();
         _loc7_.color = UIConfig.UI_WHITE;
         _loc7_.setPosition(_loc4_.x,_loc4_.y + 18);
         _loc7_.text = this._data.famillyName;
         addChild(_loc7_);
         var _loc8_:DisplayObject = new LineHPicF();
         _loc8_.x = _contentBg.x + 3;
         _loc8_.y = _loc3_.y + 44;
         _loc8_.width = _contentBg.width - 6;
         addChild(_loc8_);
         var _loc9_:TextArea2 = new TextArea2(UIConfig.UI_ORANGE);
         _loc9_.hasGlow = true;
         _loc9_.adjustContent = true;
         _loc9_.width = _contentBg.width - UIConfig.CONTENT_GAP * 2;
         _loc9_.setPosition(_loc3_.x,_loc8_.y + 6);
         _loc9_.text = param1;
         addChild(_loc9_);
         setSize(_width,_loc9_.y + _loc9_.height + 35);
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         this.okBtn = new MButtonF();
         this.okBtn.isScale9Grid = true;
         this.okBtn.text = CN.COMMON_OK;
         addChild(this.okBtn);
         this.okBtn.addEventListener(MouseEvent.CLICK,this.okHandler,false,0,true);
         this.cancelBtn = new MButtonF();
         this.cancelBtn.isScale9Grid = true;
         this.cancelBtn.text = CN.COMMON_CANCEL;
         addChild(this.cancelBtn);
         this.cancelBtn.addEventListener(MouseEvent.CLICK,this.cancelHandler,false,0,true);
      }
      
      override protected function drawWindowLayout() : void
      {
         super.drawWindowLayout();
         if(this.okBtn)
         {
            this.okBtn.y = _height - this.okBtn.height - UIConfig.BORDER_GAP;
            this.cancelBtn.y = this.okBtn.y;
            if(this.viewPlayerBtn)
            {
               this.viewPlayerBtn.x = (_width - this.viewPlayerBtn.width - this.okBtn.width - this.cancelBtn.width - 20) / 2;
               this.okBtn.x = this.viewPlayerBtn.x + this.viewPlayerBtn.width + 10;
               this.cancelBtn.x = this.okBtn.x + this.okBtn.width + 10;
               this.viewPlayerBtn.y = this.okBtn.y;
            }
            else
            {
               this.okBtn.x = 40;
               this.cancelBtn.x = _width - this.cancelBtn.width - 40;
            }
         }
      }
      
      private function createHasIconWindow(param1:String, param2:String, param3:String, param4:int) : void
      {
         var _loc5_:TextArea2 = new TextArea2();
         _loc5_.setPosition(_contentBg.x + UIConfig.CONTENT_GAP,_contentBg.y + UIConfig.CONTENT_GAP);
         _loc5_.adjustContent = true;
         _loc5_.width = _contentBg.width - UIConfig.CONTENT_GAP * 2;
         _loc5_.htmlText = param1;
         addChild(_loc5_);
         var _loc6_:DisplayObject = new LineHPicF();
         _loc6_.x = _contentBg.x + 3;
         _loc6_.y = _loc5_.y + _loc5_.height;
         _loc6_.width = _contentBg.width - 6;
         addChild(_loc6_);
         var _loc7_:SimpleItemCell = new SimpleItemCell();
         var _loc8_:ItemData = ItemFactory.createSingleItem(param4);
         _loc7_.setPosition(_loc5_.x,_loc6_.y + 6);
         _loc7_.itemData = _loc8_;
         _loc7_.label = "1";
         addChild(_loc7_);
         var _loc9_:TextArea2 = new TextArea2(UIConfig.UI_GREEN);
         _loc9_.setPosition(_loc7_.x + 42 + UIConfig.CONTENT_GAP,_loc7_.y);
         _loc9_.adjustContent = true;
         _loc9_.width = _contentBg.width - _loc9_.x - UIConfig.CONTENT_GAP;
         _loc9_.htmlText = param2;
         addChild(_loc9_);
         var _loc10_:TextArea2 = new TextArea2(UIConfig.UI_ORANGE);
         _loc10_.setPosition(_contentBg.x + 3,Math.max(_loc7_.y + 50,_loc9_.y + _loc9_.height + 4));
         _loc10_.width = _contentBg.width - 6;
         _loc10_.adjustContent = true;
         _loc10_.setSkin(MPane_background);
         _loc10_.paddingH = _loc10_.paddingV = 4;
         _loc10_.htmlText = param3;
         addChild(_loc10_);
         _loc5_.hasGlow = _loc9_.hasGlow = _loc10_.hasGlow = true;
         setSize(_width,_loc10_.y + _loc10_.height + 35);
      }
      
      private function viewPlayHandler(param1:MouseEvent) : void
      {
         if(this._data)
         {
            API.ui.clickCharacter(this._data.charId);
         }
      }
      
      public function updateDaTanView(param1:Object = null) : void
      {
         var _loc2_:String = "";
         var _loc3_:String = "";
         if(param1)
         {
            if(param1.errorCode == 0)
            {
               _loc3_ = "  ";
               _loc2_ = CN.replaceString(LangUtil.get("DATA_INFOSTR_1"),param1.channelId,this._data.name,StringTool.getMapString(param1.map),Math.floor(param1.x / 100),Math.floor(param1.y / 100));
            }
            else if(param1.errorCode == 2)
            {
               _loc3_ = LangUtil.get("DATAN_PROMPT_1");
               _loc2_ = CN.replaceString(LangUtil.get("DATA_INFOSTR_2"),this._data.name);
            }
            else if(param1.errorCode == 1)
            {
               _loc3_ = CN.replaceString(LangUtil.get("DATAN_PROMPT_2"),getFindEnemyString());
               _loc2_ = CN.replaceString(LangUtil.get("DATA_INFOSTR_2"),this._data.name);
            }
         }
         else
         {
            _loc3_ = "  ";
            _loc2_ = CN.replaceString(LangUtil.get("DATA_INFOSTR_3"),this._data.name);
         }
         this._textArea1.htmlText = _loc2_;
         this._textArea2.htmlText = _loc3_;
      }
      
      private function createTextWindow(param1:String, param2:String, param3:String) : void
      {
         var _loc7_:DisplayObject = null;
         var _loc8_:TextArea2 = null;
         var _loc4_:TextArea2 = new TextArea2();
         _loc4_.setPosition(_contentBg.x + UIConfig.CONTENT_GAP,_contentBg.y + UIConfig.CONTENT_GAP);
         _loc4_.adjustContent = true;
         _loc4_.width = _contentBg.width - UIConfig.CONTENT_GAP * 2;
         _loc4_.htmlText = param1;
         addChild(_loc4_);
         var _loc5_:DisplayObject = new LineHPicF();
         _loc5_.x = _contentBg.x + 3;
         _loc5_.y = _loc4_.y + _loc4_.height;
         _loc5_.width = _contentBg.width - 6;
         addChild(_loc5_);
         var _loc6_:TextArea2 = new TextArea2(UIConfig.UI_GREEN);
         _loc6_.setPosition(_loc4_.x,_loc5_.y + 6);
         _loc6_.adjustContent = true;
         _loc6_.width = _loc4_.width;
         _loc6_.htmlText = param2;
         addChild(_loc6_);
         if(param3)
         {
            _loc7_ = new LineHPicF();
            _loc7_.x = _loc5_.x;
            _loc7_.y = _loc6_.y + _loc6_.height;
            _loc7_.width = _loc5_.width;
            addChild(_loc7_);
            _loc8_ = new TextArea2(UIConfig.UI_RED);
            _loc8_.setPosition(_loc4_.x,_loc7_.y + 6);
            _loc8_.width = _loc4_.width;
            _loc8_.adjustContent = true;
            _loc8_.htmlText = param3;
            addChild(_loc8_);
            _loc8_.hasGlow = true;
         }
         _loc4_.hasGlow = _loc6_.hasGlow = true;
         if(_loc8_)
         {
            setSize(_width,_loc8_.y + _loc8_.height + 35);
         }
         else
         {
            setSize(_width,_loc6_.y + _loc6_.height + 35);
         }
      }
      
      private function cancelHandler(param1:MouseEvent) : void
      {
         if(this._cancelFun != null)
         {
            if(this._data == null)
            {
               this._cancelFun();
            }
            else
            {
               this._cancelFun(this._data);
            }
         }
         this.onCloseBtnClick(null);
      }
      
      private function createDaTanPlayerWindow(param1:String, param2:String, param3:Object) : void
      {
         var _loc7_:PortraitHead = null;
         this._viewType = 1;
         this._data = param3;
         this._textArea = new TextArea2(UIConfig.UI_ORANGE);
         this._textArea.verticalAlign = this._textArea.horizontalAlign = true;
         this._textArea.algin = "center";
         this._textArea.width = _contentBg.width - UIConfig.CONTENT_GAP * 2;
         this._textArea.hasGlow = true;
         this._textArea.adjustContent = true;
         this._textArea.setPosition(_contentBg.x,_contentBg.y + UIConfig.CONTENT_GAP);
         addChild(this._textArea);
         this._textArea.text = param1;
         var _loc4_:DisplayObject = new MPane_background();
         _loc4_.width = _contentBg.width - 12;
         _loc4_.height = 80;
         _loc4_.x = _contentBg.x + 6;
         _loc4_.y = this._textArea.y + this._textArea.textField.height + 4;
         addChild(_loc4_);
         var _loc5_:Sprite = new MGrid_background();
         _loc5_.x = _loc4_.x + 7;
         _loc5_.y = _loc4_.y + 7;
         if(this._data.hasOwnProperty("face") && this._data.face > 0)
         {
            _loc7_ = new PortraitHead(true,40,40,PortraitHead.TYPE_CHAR);
            _loc7_.skin = this._data.face;
            _loc7_.x = _loc7_.y = 20;
            _loc5_.addChild(_loc7_);
         }
         addChild(_loc5_);
         this._textArea1 = new TextArea2();
         this._textArea1.width = _contentBg.width - 45;
         this._textArea1.hasGlow = true;
         this._textArea1.adjustContent = true;
         var _loc6_:TextFormat = this._textArea1.textFormat;
         _loc6_.leading = 4;
         this._textArea1.textFormat = _loc6_;
         this._textArea1.setPosition(_loc5_.x + _loc5_.width + 5,_loc5_.y - 3);
         addChild(this._textArea1);
         this._textArea2 = new TextArea2(UIConfig.UI_RED);
         this._textArea2.hasGlow = true;
         this._textArea2.adjustContent = true;
         this._textArea2.width = _contentBg.width - UIConfig.CONTENT_GAP * 2;
         this._textArea2.setPosition(_loc5_.x,_loc4_.y + _loc4_.height);
         this._textArea2.text = param2;
         addChild(this._textArea2);
         this._caiLiaoBox = new ItemCaiLiaoBox(true);
         this._caiLiaoBox.setSize(60,64);
         this._caiLiaoBox.setPosition(_loc4_.x + _loc4_.width - this._caiLiaoBox.width - 15,_loc4_.y - 13);
         this._caiLiaoBox.itemCell.itemData = getFindEnemyItemData();
         addChild(this._caiLiaoBox);
         this.updateDaTanView(null);
         setSize(_width,this._textArea2.y + 55);
         EventManager.addEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDataChanged);
         this.itemDataChanged(null);
      }
   }
}

