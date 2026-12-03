package com.mxw.uifl.controls.marry
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.flower.FlowerCharInfo;
   import com.mxw.data.flower.FlowerInfo;
   import com.mxw.data.flower.FlowerSenderInfo;
   import com.mxw.roles.avatar.CharacterSprite;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class MarryZengHuaWindow extends UIWindow
   {
      
      private static const CHAR_WIDTH:Number = 146;
      
      private static const CHAR_HEIGHT:Number = 208;
      
      private var _zenghuaCells:Array;
      
      private var _rtbg:DisplayObject;
      
      private var charBackground:Sprite;
      
      private var myImgChar:CharacterSprite;
      
      private var _receiveInfo:MGlowLabel;
      
      private var _receiveLogs:Array;
      
      private var _infoField:TextArea2;
      
      private var charBg:Sprite;
      
      public function MarryZengHuaWindow()
      {
         super(550,415,true);
         title = LangUtil.get("ZENGHUA_WINDOW_TITLE");
      }
      
      private function onAddStageHand(param1:Event) : void
      {
         API.customHander.addTick(this.myImgChar);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         var _loc3_:MarryZengHuaCell = null;
         var _loc4_:MarryZengHuaLogCell = null;
         var _loc2_:int = 0;
         while(_loc2_ < this._zenghuaCells.length)
         {
            _loc3_ = this._zenghuaCells[_loc2_];
            _loc3_.destory();
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < this._receiveLogs.length)
         {
            _loc4_ = this._receiveLogs[_loc2_];
            _loc4_.destroy();
            _loc2_++;
         }
         while(this.numChildren > 0)
         {
            this.removeChildAt(0);
         }
         this.myImgChar.removeEventListener(Event.ADDED_TO_STAGE,this.onAddStageHand);
         this.myImgChar.removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemoveHand);
         super.onCloseBtnClick(param1);
      }
      
      private function zengHuaHandler(param1:int) : void
      {
         var _loc2_:int = MarryTableManager.getInstance().receiveID;
         MarryTableManager.getInstance().requestZengHua(_loc2_,param1);
      }
      
      override protected function createChildren() : void
      {
         var _loc2_:DisplayObject = null;
         var _loc3_:DisplayObject = null;
         var _loc6_:MarryZengHuaLogCell = null;
         var _loc7_:uint = 0;
         var _loc8_:MarryZengHuaCell = null;
         setContentBgPos(UIConfig.CONTENT_GAP,30);
         this._rtbg = new MPane_background();
         addChild(this._rtbg);
         this._rtbg.width = _contentBg.width - 160;
         this._rtbg.height = _contentBg.height - UIConfig.CONTENT_GAP - 2;
         this._rtbg.x = _contentBg.width - this._rtbg.width + UIConfig.TEXT_GAP;
         this._rtbg.y = _contentBg.y + UIConfig.BORDER_GAP;
         this.charBg = new UISwfMovieClipAgent("UISwf_RankWindow_CharBg",true).mcIgnoreLoading;
         this.charBg.x = _contentBg.x + UIConfig.BORDER_GAP;
         this.charBg.y = _contentBg.y + UIConfig.BORDER_GAP;
         addChild(this.charBg);
         this.charBackground = new UISwfMovieClipAgent("UISwf_Char_EquipFront_background",true).mcIgnoreLoading;
         this.charBg.addChild(this.charBackground);
         var _loc1_:int = MarryTableManager.getInstance().receiveFace;
         this.setImgChar(_loc1_);
         _loc2_ = new MPane_background();
         _loc2_.width = 147;
         _loc2_.height = 70;
         _loc2_.x = _contentBg.x + UIConfig.BORDER_GAP;
         _loc2_.y = _contentBg.y + 213;
         addChild(_loc2_);
         this._infoField = new TextArea2();
         this._infoField.leading = 4;
         this._infoField.hasGlow = true;
         this._infoField.setSize(_loc2_.width,_loc2_.height - 2 * UIConfig.BORDER_GAP);
         this._infoField.setPosition(_loc2_.x + 2,_loc2_.y + UIConfig.BORDER_GAP);
         addChild(this._infoField);
         _loc3_ = new MPane_background();
         _loc3_.width = 147;
         _loc3_.height = 85;
         _loc3_.x = _contentBg.x + UIConfig.BORDER_GAP;
         _loc3_.y = _loc2_.y + _loc2_.height + 2;
         addChild(_loc3_);
         var _loc4_:TextArea2 = new TextArea2();
         _loc4_.leading = 2;
         _loc4_.hasGlow = true;
         _loc4_.setSize(_loc3_.width,_loc3_.height + 2 * UIConfig.BORDER_GAP);
         _loc4_.setPosition(_loc3_.x + 2,_loc3_.y + UIConfig.BORDER_GAP);
         _loc4_.htmlText = LangUtil.get("ZENGHUA_SHUOMING_TXT");
         addChild(_loc4_);
         this._receiveInfo = new MGlowLabel();
         addChild(this._receiveInfo);
         this._receiveInfo.adjustContent = false;
         this._receiveInfo.setSize(this._rtbg.width - 2 * UIConfig.BORDER_GAP,20);
         this._receiveInfo.setPosition(this._rtbg.x + UIConfig.BORDER_GAP,this._rtbg.y + UIConfig.BORDER_GAP);
         this._receiveInfo.color = UIConfig.UI_YELLOW;
         this._receiveInfo.align = "center";
         this._receiveLogs = [];
         var _loc5_:uint = 0;
         while(_loc5_ < 5)
         {
            _loc6_ = new MarryZengHuaLogCell();
            addChild(_loc6_);
            _loc6_.setPosition(this._rtbg.x + 2 * UIConfig.CONTENT_GAP,this._rtbg.y + 32 + _loc5_ * _loc6_.height);
            this._receiveLogs.push(_loc6_);
            _loc5_++;
         }
         this._zenghuaCells = [];
         _loc5_ = 0;
         while(_loc5_ < 2)
         {
            _loc7_ = 0;
            while(_loc7_ < 2)
            {
               if(_loc5_ == 1 && _loc7_ == 1)
               {
                  break;
               }
               _loc8_ = new MarryZengHuaCell();
               addChild(_loc8_);
               _loc8_.setPosition(this._rtbg.x + UIConfig.CONTENT_GAP + _loc7_ * _loc8_.width,this._rtbg.y + 200 + _loc5_ * 80);
               _loc8_.zengHuaFunc = this.zengHuaHandler;
               this._zenghuaCells.push(_loc8_);
               _loc7_++;
            }
            _loc5_++;
         }
      }
      
      public function updateView(param1:FlowerCharInfo) : void
      {
         var _loc9_:MarryZengHuaLogCell = null;
         var _loc10_:FlowerSenderInfo = null;
         var _loc11_:MarryZengHuaCell = null;
         var _loc12_:FlowerInfo = null;
         if(!param1)
         {
            return;
         }
         var _loc2_:String = MarryTableManager.getInstance().receiveName;
         var _loc3_:int = MarryTableManager.getInstance().receiveLevel;
         var _loc4_:int = MarryTableManager.getInstance().youHaoDu;
         this._infoField.htmlText = CN.replaceString(LangUtil.get("ZENGHUA_CHAR_INFO_TXT"),_loc2_,_loc3_,_loc4_);
         this._receiveInfo.text = CN.replaceString(LangUtil.get("ZENGHUA_RECEIVE_INFO"),param1.count,param1.weeklyFlowers,param1.totalFlowers);
         var _loc5_:Array = param1.flowerDayLogInfo;
         var _loc6_:int = _loc5_.length < this._receiveLogs.length ? int(_loc5_.length) : int(this._receiveLogs.length);
         _loc6_ = _loc6_ > 5 ? 5 : _loc6_;
         var _loc7_:uint = 0;
         while(_loc7_ < _loc6_)
         {
            _loc9_ = this._receiveLogs[_loc7_];
            _loc10_ = _loc5_[_loc7_];
            _loc9_.updateView(_loc10_,false);
            _loc7_++;
         }
         var _loc8_:Array = param1.flowerInfo;
         _loc7_ = 0;
         while(_loc7_ < this._zenghuaCells.length)
         {
            _loc11_ = this._zenghuaCells[_loc7_];
            _loc12_ = _loc8_[_loc7_];
            _loc11_.updateView(_loc12_.flowerid,_loc12_.count,_loc12_.exp,_loc12_.cost,_loc12_.youhaodu);
            _loc7_++;
         }
      }
      
      private function setImgChar(param1:int) : void
      {
         this.myImgChar = API.characterHandler.getCharAliveLookJustFace(param1) as CharacterSprite;
         this.myImgChar.x = CHAR_WIDTH >> 1;
         this.myImgChar.y = CHAR_HEIGHT - 35;
         this.myImgChar.addEventListener(Event.ADDED_TO_STAGE,this.onAddStageHand);
         this.myImgChar.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemoveHand);
         this.charBg.addChild(this.myImgChar);
      }
      
      private function onRemoveHand(param1:Event) : void
      {
         API.customHander.removeTick(this.myImgChar);
      }
      
      override protected function drawWindowLayout() : void
      {
         super.drawWindowLayout();
         _contentBg.height = _height - 40;
      }
   }
}

