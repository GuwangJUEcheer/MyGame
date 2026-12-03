package com.mxw.uifl.controls.marry
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.flower.FlowerCharInfo;
   import com.mxw.data.flower.FlowerSenderInfo;
   import com.mxw.roles.avatar.CharacterSprite;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   
   public class MyFlowerWindow extends UIWindow
   {
      
      private static const CHAR_WIDTH:Number = 146;
      
      private static const CHAR_HEIGHT:Number = 208;
      
      private var _rtbg:DisplayObject;
      
      private var _descField:TextArea2;
      
      private var charBackground:Sprite;
      
      private var myImgChar:CharacterSprite;
      
      private var _receiveInfo:MGlowLabel;
      
      private var _receiveLogs:Array;
      
      private var charBg:Sprite;
      
      public function MyFlowerWindow()
      {
         super(550,304,true);
         title = LangUtil.get("ZENGHUA_XIANHUA");
      }
      
      private function onAddStageHand(param1:Event) : void
      {
         API.customHander.addTick(this.myImgChar);
      }
      
      public function updateView(param1:FlowerCharInfo) : void
      {
         var _loc4_:uint = 0;
         var _loc5_:MarryZengHuaLogCell = null;
         var _loc6_:FlowerSenderInfo = null;
         if(!param1)
         {
            return;
         }
         this._receiveInfo.text = CN.replaceString(LangUtil.get("ZENGHUA_RECEIVE_INFO"),param1.count,param1.weeklyFlowers,param1.totalFlowers);
         var _loc2_:Array = param1.flowerDayLogInfo;
         var _loc3_:int = _loc2_.length < this._receiveLogs.length ? int(_loc2_.length) : int(this._receiveLogs.length);
         _loc3_ = _loc3_ > 6 ? 6 : _loc3_;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = this._receiveLogs[_loc4_];
            _loc6_ = _loc2_[_loc4_];
            _loc5_.updateView(_loc6_,true);
            _loc4_++;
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
      
      override protected function createChildren() : void
      {
         var _loc2_:MarryZengHuaLogCell = null;
         setContentBgPos(UIConfig.CONTENT_GAP,30);
         this._rtbg = new MPane_background();
         addChild(this._rtbg);
         this._rtbg.width = _contentBg.width - 162;
         this._rtbg.height = _contentBg.height - 2 * UIConfig.BORDER_GAP - 42;
         this._rtbg.x = _contentBg.width - this._rtbg.width + UIConfig.BORDER_GAP;
         this._rtbg.y = _contentBg.y + UIConfig.BORDER_GAP;
         this.charBg = new UISwfMovieClipAgent("UISwf_RankWindow_CharBg",true).mcIgnoreLoading;
         this.charBg.x = _contentBg.x + UIConfig.BORDER_GAP;
         this.charBg.y = _contentBg.y + UIConfig.BORDER_GAP;
         addChild(this.charBg);
         this.charBackground = new UISwfMovieClipAgent("UISwf_Char_EquipFront_background",true).mcIgnoreLoading;
         this.charBg.addChild(this.charBackground);
         this.setImgChar(API.dataCenter.stats.face);
         this._receiveInfo = new MGlowLabel();
         addChild(this._receiveInfo);
         this._receiveInfo.adjustContent = false;
         this._receiveInfo.setSize(this._rtbg.width - 2 * UIConfig.BORDER_GAP,20);
         this._receiveInfo.setPosition(this._rtbg.x + UIConfig.BORDER_GAP,this._rtbg.y + UIConfig.BORDER_GAP);
         this._receiveInfo.color = UIConfig.UI_YELLOW;
         this._receiveInfo.align = "center";
         this._receiveLogs = [];
         var _loc1_:uint = 0;
         while(_loc1_ < 6)
         {
            _loc2_ = new MarryZengHuaLogCell();
            addChild(_loc2_);
            _loc2_.setPosition(this._rtbg.x + 2 * UIConfig.CONTENT_GAP,this._rtbg.y + 28 + _loc1_ * _loc2_.height);
            this._receiveLogs.push(_loc2_);
            _loc1_++;
         }
         this._descField = new TextArea2(UIConfig.UI_GREEN);
         this._descField.setSize(_contentBg.width - UIConfig.BORDER_GAP * 2,40);
         this._descField.setPosition(this.charBg.x,this.charBg.y + 213);
         this._descField.text = LangUtil.get("XIANHUA_DESC");
         addChild(this._descField);
      }
      
      override protected function drawWindowLayout() : void
      {
         super.drawWindowLayout();
         _contentBg.height = _height - 40;
      }
   }
}

