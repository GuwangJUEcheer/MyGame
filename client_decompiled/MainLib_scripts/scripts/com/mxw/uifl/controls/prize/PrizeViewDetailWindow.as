package com.mxw.uifl.controls.prize
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.PicTool;
   import com.mxw.uifl.base.controls.Box;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.controls.tips.MToolTipItem;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.MessageTipPane2;
   import com.mxw.uifl.events.PrizeWindowEvent;
   import com.mxw.uifl.utils.EquipAptitudeUtil;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.filters.GlowFilter;
   import flash.geom.Point;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import flash.utils.Timer;
   
   public class PrizeViewDetailWindow extends MWindow
   {
      
      private var _curBlue:int = 6;
      
      private var timer:Timer;
      
      private var _curSpeed:int = 2;
      
      private var itemTip:MToolTipItem;
      
      private var giftBtn:MButton3;
      
      private var equipAnimationF:MovieClip;
      
      private var timeText:TextField;
      
      private var iconBg:Sprite;
      
      private var tipText:TextField;
      
      private var data:Object;
      
      private var tipBox:Box;
      
      private var _currGiftIndex:int = -1;
      
      private var leftTime:int;
      
      private var icon:MovieClip;
      
      private var aptitudeIcon:Sprite;
      
      public function PrizeViewDetailWindow()
      {
         super();
         this.createUI();
      }
      
      private function __onTick(param1:TimerEvent) : void
      {
         --this.leftTime;
         this.leftTime = this.leftTime <= 0 ? 0 : this.leftTime;
         var _loc2_:* = Math.floor(this.leftTime / 60) + "";
         _loc2_ = _loc2_.length < 2 ? "0" + _loc2_ : _loc2_;
         var _loc3_:* = int(this.leftTime % 60) + "";
         _loc3_ = _loc3_.length < 2 ? "0" + _loc3_ : _loc3_;
         this.timeText.text = "00:" + _loc2_ + ":" + _loc3_;
         this.giftBtn.enabled = false;
      }
      
      public function stop() : void
      {
         if(this.timer)
         {
            this.timer.stop();
         }
      }
      
      private function removeData() : void
      {
         if(this.itemTip)
         {
            this.itemTip.removeTip();
            this.itemTip = null;
         }
         if(this.iconBg)
         {
            BaseUtil.removeAllChild(this.iconBg);
         }
      }
      
      private function resetData() : void
      {
         this.timeText.text = "00:00:00";
         this.timeText.textColor = 16776960;
         if(this.timer)
         {
            this.timer.stop();
            this.timer = null;
         }
         this.giftBtn.enabled = true;
         removeEventListener(Event.ENTER_FRAME,this.__onEnterFrame);
      }
      
      private function __onEnterFrame(param1:Event) : void
      {
         this.giftBtn.filters = [new GlowFilter(16773120,1,this._curBlue,this._curBlue)];
         this.giftBtn.enabled = true;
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
      
      private function __onGiftBtnClick(param1:MouseEvent) : void
      {
         var _loc2_:PrizeWindowEvent = null;
         var _loc3_:Point = null;
         var _loc4_:MovieClip = null;
         if(API.dataCenter.isPackgeFull())
         {
            API.ui.content.showMessageTipPane2(MessageTipPane2.TYPE_BAG_FULL);
            return;
         }
         if(this.giftBtn.enabled)
         {
            if(this.icon)
            {
               _loc3_ = new Point(0,0);
               _loc3_ = this.icon.localToGlobal(_loc3_);
               _loc4_ = BaseUtil.getMCCopy(this.icon);
               _loc4_.x = _loc3_.x;
               _loc4_.y = _loc3_.y;
               API.ui.content.showItemFlyAnimation(_loc4_);
            }
            this.giftBtn.filters = null;
            removeEventListener(Event.ENTER_FRAME,this.__onEnterFrame);
            this.giftBtn.enabled = false;
            _loc2_ = new PrizeWindowEvent(PrizeWindowEvent.GET_VIEW_GIFT);
            _loc2_.giftId = this._currGiftIndex;
            EventManager.dispatchEvent(_loc2_);
            if(API.ui.content.prizeViewBar)
            {
               API.ui.content.prizeViewBar.removeFlash();
            }
         }
         this.onCloseBtnClick(param1);
      }
      
      private function createUI() : void
      {
         var giftPackageIcon:Sprite;
         var format:TextFormat;
         var background2:Sprite = null;
         var giftPackageIconBg:Sprite = null;
         background = new MWindowSmall_background();
         background.width = 285;
         background.height = 215;
         addChild(background);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         background2 = new MYellow_background();
         background2.width = background.width - 12;
         background2.height = background.height - 30 - 32;
         background2.x = 6;
         background2.y = 30;
         addChild(background2);
         giftPackageIcon = new GiftIconF();
         giftPackageIconBg = new MGrid_background();
         giftPackageIconBg.width = giftPackageIconBg.height = 50;
         giftPackageIcon.x = giftPackageIconBg.width - giftPackageIcon.width >> 1;
         giftPackageIcon.y = giftPackageIconBg.height - giftPackageIcon.height >> 1;
         giftPackageIconBg.addChild(giftPackageIcon);
         giftPackageIconBg.x = 12;
         giftPackageIconBg.y = background2.y + 6;
         addChild(giftPackageIconBg);
         format = new TextFormat();
         format.font = "Tahoma";
         format.size = 24;
         format.color = 65280;
         format.align = TextFormatAlign.CENTER;
         this.timeText = new TextField();
         this.timeText.setTextFormat(format);
         this.timeText.defaultTextFormat = format;
         this.timeText.selectable = false;
         this.timeText.width = background2.width - 55;
         this.timeText.filters = BaseUtil.getGlowFilter();
         this.timeText.x = giftPackageIconBg.x + giftPackageIconBg.width;
         this.timeText.y = giftPackageIconBg.y + 11;
         addChild(this.timeText);
         this.tipBox = new Box();
         this.tipBox.setSize(260,46);
         this.tipBox.x = background2.x + 5;
         this.tipBox.y = giftPackageIconBg.y + giftPackageIconBg.height + 5;
         this.tipText = new TextField();
         this.tipBox.addContentChild(this.tipText);
         with(this.tipText)
         {
            selectable = false;
            wordWrap = true;
            width = 260 - 4;
            filters = BaseUtil.getGlowFilter();
            textColor = 16776960;
            multiline = true;
            htmlText = CN.PRIZE_VIEW_DETAIL_WINDOW_SAY;
            height = textHeight + 6;
         }
         addChild(this.tipBox);
         this.giftBtn = new MButtonF();
         this.giftBtn.isScale9Grid = false;
         this.giftBtn.width = 54;
         this.giftBtn.text = CN.PRIZE_VIEW_DETAIL_WINDOW_LINGJIANG;
         this.giftBtn.x = background.width - this.giftBtn.width >> 1;
         this.giftBtn.y = background.height - this.giftBtn.height - 5;
         this.giftBtn.addEventListener(MouseEvent.CLICK,this.__onGiftBtnClick,false,0,true);
         addChild(this.giftBtn);
         title = CN.PRIZE_VIEW_DETAIL_WINDOW_TITLE;
         titleTextField.y = 2;
         closeBtn.x = background.width - closeBtn.width - 4;
         closeBtn.y = 4;
      }
      
      private function __onTimerComplete(param1:TimerEvent = null) : void
      {
         this.resetData();
         addEventListener(Event.ENTER_FRAME,this.__onEnterFrame,false,0,true);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         if(parent)
         {
            parent.removeChild(this);
         }
      }
      
      public function setData(param1:int, param2:int, param3:int) : void
      {
         if(this._currGiftIndex == param1 && param2 == 0)
         {
            return;
         }
         this.removeData();
         this._currGiftIndex = param1;
         var _loc4_:Object = ImgUtil.getImg(ImgType.Gift,"firstlogin");
         this.data = _loc4_[param1];
         var _loc5_:ItemData = ItemFactory.createSingleItem(this.data.itemid);
         _loc5_.count = this.data.count;
         _loc5_.canTrade = false;
         this.iconBg = new MGrid_background();
         this.icon = PicTool.getItemPic(this.data.itemid,PicTool.ICON);
         this.icon.x = this.icon.y = 3;
         this.iconBg.x = background.width - this.iconBg.width >> 1;
         this.iconBg.y = this.tipBox.y + this.tipBox.height + 2;
         this.iconBg.addChild(this.icon);
         var _loc6_:TextFormat = new TextFormat();
         _loc6_.align = TextFormatAlign.RIGHT;
         var _loc7_:TextField = new TextField();
         _loc7_.width = 40;
         _loc7_.height = 18;
         _loc7_.selectable = false;
         _loc7_.filters = BaseUtil.getGlowFilter();
         _loc7_.setTextFormat(_loc6_);
         _loc7_.defaultTextFormat = _loc6_;
         _loc7_.text = this.data.count;
         _loc7_.y = 22;
         _loc7_.textColor = 16777215;
         this.iconBg.addChild(_loc7_);
         addChild(this.iconBg);
         this.itemTip = MToolTipItem.createToolTip(stage,this.iconBg,_loc5_,API.dataCenter.getEquipedItemById(this.data.itemid));
         if(_loc5_.hasOwnProperty("aptitude"))
         {
            this.aptitudeIcon = EquipAptitudeUtil.createAptitudeIconByItem(_loc5_);
            if(this.aptitudeIcon)
            {
               this.aptitudeIcon.mouseChildren = this.aptitudeIcon.mouseEnabled = false;
               this.iconBg.addChild(this.aptitudeIcon);
            }
            this.equipAnimationF = EquipAptitudeUtil.createEquipAnimationByItem(_loc5_);
            if(this.equipAnimationF)
            {
               this.equipAnimationF.mouseChildren = this.equipAnimationF.mouseEnabled = false;
               this.iconBg.addChild(this.equipAnimationF);
            }
         }
         if(param2 > 0)
         {
            if(this.timer)
            {
               this.resetData();
            }
            this.timeText.textColor = 65280;
            this.leftTime = param2;
            this.giftBtn.filters = null;
            this.giftBtn.enabled = false;
            this._curBlue = 6;
            this._curSpeed = 2;
            this.giftBtn.enabled = false;
            this.timer = new Timer(1000,param2);
            this.timer.addEventListener(TimerEvent.TIMER,this.__onTick,false,0,true);
            this.timer.addEventListener(TimerEvent.TIMER_COMPLETE,this.__onTimerComplete,false,0,true);
            this.timer.start();
         }
         else
         {
            this.resetData();
            this.timeText.text = "00:00:00";
            this.timeText.textColor = 16776960;
            this.giftBtn.enabled = true;
            addEventListener(Event.ENTER_FRAME,this.__onEnterFrame,false,0,true);
         }
      }
   }
}

