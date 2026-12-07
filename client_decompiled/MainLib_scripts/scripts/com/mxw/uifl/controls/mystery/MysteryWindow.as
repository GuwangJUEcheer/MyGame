package com.mxw.uifl.controls.mystery
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.common.ui.passtimer.CommonPassTimer;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.utils.setTimeout;
   
   public class MysteryWindow extends UIWindow
   {
      
      private var _refMoneyLabel:MGlowLabel;
      
      private var _itemid:int;
      
      private var _cells:Array;
      
      private var _timeLabel:CommonPassTimer;
      
      private var _prizeIcon:Sprite;
      
      private const refMoney:int = 50;
      
      private var _refBtn:MButton3;
      
      private var _paneSkin:DisplayObject;
      
      public function MysteryWindow()
      {
         super(275,394,true);
      }
      
      public function destroy() : void
      {
         var _loc1_:MysteryCell = null;
         this._timeLabel.stop();
         this._refBtn.removeEventListener(MouseEvent.CLICK,this.refItemHandler);
         var _loc2_:uint = 0;
         while(_loc2_ < this._cells.length)
         {
            _loc1_ = this._cells[_loc2_];
            _loc1_.destroy();
            _loc2_++;
         }
      }
      
      private function initUI() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:MysteryCell = null;
         this._paneSkin = new MPane_background();
         this._paneSkin.y = _contentBg.y + UIConfig.BORDER_GAP;
         this._paneSkin.x = _contentBg.x + UIConfig.BORDER_GAP;
         this._paneSkin.width = _contentBg.width - UIConfig.BORDER_GAP * 2;
         this._paneSkin.height = _contentBg.height - UIConfig.BORDER_GAP * 2;
         addChild(this._paneSkin);
         this._cells = [];
         var _loc4_:uint = 0;
         while(_loc4_ < 12)
         {
            _loc3_ = new MysteryCell();
            _loc3_.x = _loc1_ * _loc3_.width + this._paneSkin.x + UIConfig.BORDER_GAP;
            _loc3_.y = _loc2_ * (_loc3_.height + 1) + this._paneSkin.y + UIConfig.BORDER_GAP;
            _loc3_.buyItemFun = this.buyItem;
            addChild(_loc3_);
            _loc1_ += 1;
            if(_loc1_ > 1)
            {
               _loc1_ = 0;
               _loc2_ += 1;
            }
            this._cells.push(_loc3_);
            _loc4_++;
         }
         this._timeLabel = new CommonPassTimer(LangUtil.get("MYSTERY_TIME_TXT"),LangUtil.get("MYSTERY_TIME_OVER"),true);
         this._timeLabel.label.color = UIConfig.UI_WHITE;
         this._timeLabel.label.align = "left";
         this._timeLabel.label.width = 128;
         this._timeLabel.label.height = 25;
         this._timeLabel.passTime = 10;
         this._timeLabel.x = _contentBg.x;
         this._timeLabel.y = _height - 27;
         this._timeLabel.mouseChildren = this._timeLabel.mouseEnabled = false;
         addChild(this._timeLabel);
         this._refMoneyLabel = new MGlowLabel();
         this._refMoneyLabel.adjustContent = false;
         this._refMoneyLabel.setSize(55,20);
         this._refMoneyLabel.setPosition(this._timeLabel.x + this._timeLabel.width,this._timeLabel.y);
         addChild(this._refMoneyLabel);
         this._prizeIcon = new Sprite();
         var _loc5_:Sprite = BaseUtil.getImageText(CN.QUAN_ICON) as Sprite;
         _loc5_.x = 10;
         var _loc6_:Sprite = new MIconGoldYuanBaoF();
         this._prizeIcon.addChild(_loc6_);
         this._prizeIcon.x = this._refMoneyLabel.x + this._refMoneyLabel.width;
         this._prizeIcon.y = this._refMoneyLabel.y + 3;
         addChild(this._prizeIcon);
         this._refBtn = new MButtonF();
         this._refBtn.width = UIConfig.btn_width_two;
         this._refBtn.x = this._prizeIcon.x + this._prizeIcon.width + 8;
         this._refBtn.y = this._prizeIcon.y - 3;
         this._refBtn.text = LangUtil.get("DEFFOR_DESINATION_REFURBISH");
         this._refBtn.addEventListener(MouseEvent.CLICK,this.refItemHandler);
         addChild(this._refBtn);
         setTimeout(this.openMysteryWindow,500);
      }
      
      private function __sureBuy(param1:int) : void
      {
         if(param1 == MDialog.OK)
         {
            MysteryManager.getInstance().requestBuyItem(this._itemid);
         }
         this._itemid = -1;
      }
      
      override protected function createChildren() : void
      {
         title = LangUtil.get("MYSTERY_WINDOW_TITLE");
         this.initUI();
      }
      
      private function openMysteryWindow() : void
      {
         this.updateview(MysteryManager.getInstance().shopInfo.items,MysteryManager.getInstance().shopInfo.remainSecs);
         this._timeLabel.start();
      }
      
      private function refItemHandler(param1:MouseEvent) : void
      {
         if(API.dataCenter.cashMoney <= this.refMoney)
         {
            API.ui.addNotice(LangUtil.get("SORRY_DEFICIENCY_COIN"));
            return;
         }
         MysteryManager.getInstance().refItem();
      }
      
      public function updateview(param1:Array, param2:int) : void
      {
         var _loc4_:MysteryCell = null;
         var _loc6_:Boolean = false;
         var _loc3_:int = param1.length > this._cells.length ? int(this._cells.length) : int(param1.length);
         var _loc5_:uint = 0;
         while(_loc5_ < _loc3_)
         {
            _loc4_ = this._cells[_loc5_];
            _loc4_.setData(param1[_loc5_]);
            _loc6_ = _loc4_.data.hasBought == 1 ? true : false;
            this.setSelled(_loc4_.data.itemid,_loc6_);
            _loc5_++;
         }
         this._timeLabel.passTime = param2;
         this._refMoneyLabel.htmlText = CN.replaceString(LangUtil.get("MYSTERY_REF_MONEY"),this.refMoney);
      }
      
      private function setSelled(param1:int, param2:Boolean) : void
      {
         var _loc3_:MysteryCell = null;
         if(param2)
         {
            _loc3_ = this.findItemByid(param1);
            if(_loc3_)
            {
               _loc3_.setSelled();
            }
         }
      }
      
      private function buyItem(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:String = null;
         if(param2 == 1 && API.dataCenter.bandMoney <= param3)
         {
            API.ui.addNotice(LangUtil.get("RIHUAN_DIANQUAN_BUGOU"));
            return;
         }
         if(param2 == 0 && API.dataCenter.cashMoney <= param3)
         {
            API.ui.addNotice(LangUtil.get("SORRY_DEFICIENCY_COIN"));
            return;
         }
         this._itemid = param1;
         if(param2 == 0)
         {
            _loc4_ = LangUtil.get("MYSTERY_SURE_BUY_YB_TIP");
         }
         else if(param2 == 1)
         {
            _loc4_ = LangUtil.get("MYSTERY_SURE_BUY_DQ_TIP");
         }
         _loc4_ = CN.replaceString(_loc4_,param3);
         MDialog.showMessageDialog(_loc4_,PopUpMananger.stage,this.__sureBuy,true,MDialog.OK | MDialog.CANCEL);
      }
      
      private function findItemByid(param1:int) : MysteryCell
      {
         var _loc2_:MysteryCell = null;
         var _loc3_:uint = 0;
         while(_loc3_ < this._cells.length)
         {
            if(Boolean(MysteryCell(this._cells[_loc3_]).data) && MysteryCell(this._cells[_loc3_]).data.itemid == param1)
            {
               return this._cells[_loc3_];
            }
            _loc3_++;
         }
         return null;
      }
   }
}

