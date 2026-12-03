package com.mxw.uifl.controls.prize
{
   import com.mxw.common.API;
   import com.mxw.common.TimerManager;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.filters.GlowFilter;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class PrizeViewBar extends MWindow
   {
      
      private var background2:Sprite;
      
      private var _curSpeed:int = 2;
      
      private var giftPackageIcon:Sprite;
      
      private var _curBlue:int = 6;
      
      private var _currGiftIndex:int = -1;
      
      private var leftTime:int;
      
      private var timeText:TextField;
      
      public function PrizeViewBar()
      {
         super();
         this.createUI();
      }
      
      private function __onEnterFrame(param1:Event) : void
      {
         this.giftPackageIcon.filters = [new GlowFilter(16773120,1,this._curBlue,this._curBlue)];
         this._curBlue += this._curSpeed * 1;
         if(this._curBlue >= 15)
         {
            this._curSpeed *= -1;
         }
         if(this._curBlue <= 6)
         {
            this._curSpeed *= -1;
         }
      }
      
      private function onMouseClickTF(param1:MouseEvent) : void
      {
      }
      
      public function stop() : void
      {
         TimerManager.getInstance().remove(this.__onTick);
      }
      
      private function __getGift(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         API.ui.content.reverseDisplay2(API.ui.content.prizeViewDetailWindow);
      }
      
      public function setData(param1:int, param2:int, param3:int) : void
      {
         if(this._currGiftIndex == param1 && param2 == 0)
         {
            return;
         }
         this._currGiftIndex = param1;
         if(param2 > 0)
         {
            this.removeFlash();
            this.timeText.textColor = 65280;
            this.leftTime = param2;
            this._curBlue = 6;
            this._curSpeed = 2;
            TimerManager.getInstance().add(this.__onTick);
         }
         else if(this.leftTime == 0)
         {
            this.leftTime = 0;
            this.timeText.text = "00:00:00";
            this.timeText.textColor = 16776960;
            addEventListener(Event.ENTER_FRAME,this.__onEnterFrame,false,0,true);
         }
      }
      
      private function createUI() : void
      {
         this.background2 = new PrizeViewBar_background();
         this.background2.addEventListener(MouseEvent.MOUSE_DOWN,this.onMouseClickTF,false,0,true);
         addChild(this.background2);
         this.giftPackageIcon = new GiftIconF();
         this.giftPackageIcon.x = 2;
         this.giftPackageIcon.y = 3;
         this.giftPackageIcon.mouseChildren = this.giftPackageIcon.mouseEnabled = false;
         addChild(this.giftPackageIcon);
         var _loc1_:MGlowLabel = new MGlowLabel();
         _loc1_.color = 16776960;
         _loc1_.text = CN.PRIZE_VIEW_BAR_CLICK_LINGQU_JIANGLI;
         _loc1_.mouseChildren = _loc1_.mouseEnabled = false;
         _loc1_.adjustContent = false;
         _loc1_.width = 80;
         _loc1_.x = 41;
         _loc1_.y = 9;
         addChild(_loc1_);
         var _loc2_:TextFormat = new TextFormat();
         _loc2_.font = "Tahoma";
         _loc2_.size = 24;
         _loc2_.color = 65280;
         _loc2_.align = TextFormatAlign.RIGHT;
         this.timeText = new TextField();
         this.timeText.mouseEnabled = false;
         this.timeText.setTextFormat(_loc2_);
         this.timeText.defaultTextFormat = _loc2_;
         this.timeText.selectable = false;
         this.timeText.width = 225;
         this.timeText.height = 30;
         this.timeText.filters = BaseUtil.getGlowFilter();
         this.timeText.x = 0;
         this.timeText.y = 1;
         this.timeText.addEventListener(MouseEvent.MOUSE_DOWN,this.onMouseClickTF,false,0,true);
         addChild(this.timeText);
         buttonMode = true;
         addEventListener(MouseEvent.CLICK,this.__getGift,false,0,true);
      }
      
      override public function get width() : Number
      {
         return this.background2.width;
      }
      
      public function removeFlash() : void
      {
         this.giftPackageIcon.filters = null;
         removeEventListener(Event.ENTER_FRAME,this.__onEnterFrame);
      }
      
      private function __onTick() : void
      {
         var _loc1_:String = null;
         var _loc2_:String = null;
         --this.leftTime;
         this.leftTime = this.leftTime <= 0 ? 0 : this.leftTime;
         if(this.leftTime > 0)
         {
            _loc1_ = Math.floor(this.leftTime / 60) + "";
            _loc1_ = _loc1_.length < 2 ? "0" + _loc1_ : _loc1_;
            _loc2_ = int(this.leftTime % 60) + "";
            _loc2_ = _loc2_.length < 2 ? "0" + _loc2_ : _loc2_;
            this.timeText.text = "00:" + _loc1_ + ":" + _loc2_;
         }
         else
         {
            TimerManager.getInstance().remove(this.__onTick);
            this.timeText.text = "00:00:00";
            this.timeText.textColor = 16776960;
            addEventListener(Event.ENTER_FRAME,this.__onEnterFrame,false,0,true);
         }
      }
      
      override public function get height() : Number
      {
         return this.background2.height;
      }
   }
}

