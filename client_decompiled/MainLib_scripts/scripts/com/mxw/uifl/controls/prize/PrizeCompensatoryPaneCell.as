package com.mxw.uifl.controls.prize
{
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.events.PrizeWindowEvent;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class PrizeCompensatoryPaneCell extends Sprite
   {
      
      private var _data:Array;
      
      private var cells:Array;
      
      public var giftGrid:Sprite;
      
      private var _icon:DisplayObject;
      
      public var selectedFrame:Sprite;
      
      private var cellIndex:int;
      
      public var getBtn:MButton3;
      
      public var giftNameText:MLabel;
      
      private var _aid:int;
      
      public function PrizeCompensatoryPaneCell()
      {
         super();
         this.init();
      }
      
      private function draw(param1:Number, param2:Number = 433) : void
      {
         graphics.clear();
         graphics.beginFill(0,0);
         graphics.drawRect(0,0,param2,param1);
         graphics.endFill();
      }
      
      public function setIconData() : void
      {
         this.cellIndex = 0;
         addEventListener(Event.ENTER_FRAME,this.__onEnterFrame);
      }
      
      private function __onMouseOut(param1:MouseEvent) : void
      {
         removeEventListener(MouseEvent.MOUSE_OUT,this.__onMouseOut);
         this.selectedFrame.visible = false;
      }
      
      private function init() : void
      {
         this.selectedFrame = new MSelected_background1();
         this.selectedFrame.width = 433;
         this.selectedFrame.height = 92;
         addChild(this.selectedFrame);
         this.giftGrid = new MGrid_background();
         this.giftGrid.width = this.giftGrid.height = 60;
         this.giftGrid.x = this.giftGrid.y = 5;
         addChild(this.giftGrid);
         this._icon = new UISwfMovieClipAgent("UISwf_PrizeCompensatory_Icon",true).mcIgnoreLoading;
         this._icon.x = this._icon.y = 8;
         addChild(this._icon);
         this.getBtn = new MButtonF();
         this.getBtn.x = 365;
         this.getBtn.y = 31;
         addChild(this.getBtn);
         this.getBtn.width = UIConfig.btn_width_four;
         this.getBtn.text = CN.PRIZE_GET_BTN;
         this.giftNameText = new MGlowLabel();
         this.giftNameText.setPosition(5,68);
         this.giftNameText.adjustContent = false;
         this.giftNameText.width = 60;
         addChild(this.giftNameText);
         this.selectedFrame.visible = false;
         addEventListener(MouseEvent.MOUSE_OVER,this.__onMouseOver,false,0,true);
         this.draw(92);
      }
      
      private function __onEnterFrame(param1:Event) : void
      {
         if(this.cellIndex < this.cells.length)
         {
            this.cells[this.cellIndex].setPic();
            ++this.cellIndex;
         }
         else
         {
            removeEventListener(Event.ENTER_FRAME,this.__onEnterFrame);
         }
      }
      
      private function __onMouseOver(param1:MouseEvent) : void
      {
         addEventListener(MouseEvent.MOUSE_OUT,this.__onMouseOut,false,0,true);
         this.selectedFrame.visible = true;
      }
      
      public function setGetState(param1:int) : void
      {
      }
      
      private function __getCompensatory(param1:MouseEvent) : void
      {
         var _loc2_:PrizeWindowEvent = new PrizeWindowEvent(PrizeWindowEvent.GET_ACTIVITY);
         _loc2_.giftId = this._aid;
         EventManager.dispatchEvent(_loc2_);
      }
      
      public function setData(param1:Array, param2:int) : void
      {
         var _loc4_:PrizeItemCell = null;
         var _loc6_:ItemData = null;
         var _loc7_:int = 0;
         var _loc8_:Array = null;
         var _loc9_:int = 0;
         var _loc10_:Object = null;
         var _loc11_:int = 0;
         var _loc12_:int = 0;
         this._data = param1;
         this._aid = param2;
         this.cells = [];
         this.giftNameText.text = "";
         var _loc3_:int = int(param1.length);
         var _loc5_:int = this.giftNameText.x + this.giftNameText.width + 5;
         _loc7_ = 0;
         while(_loc7_ < _loc3_)
         {
            _loc4_ = new PrizeItemCell();
            _loc4_.x = _loc5_ + (_loc4_.width + 2) * (_loc7_ % 7);
            _loc4_.y = 5 + (_loc4_.height + 2) * Math.floor(_loc7_ / 7);
            if(param1[_loc7_].itemId < 1000)
            {
               _loc4_.setPetData(param1[_loc7_]);
            }
            else if(param1[_loc7_].canTrade != 2)
            {
               _loc6_ = ItemFactory.createSingleItem(param1[_loc7_].itemId);
               _loc6_.canTrade = param1[_loc7_].canTrade != 0;
               _loc6_.count = param1[_loc7_].itemNum;
               if(_loc6_ is EqpData)
               {
                  EqpData(_loc6_).aptitude = param1[_loc7_].aptitude;
                  _loc8_ = [];
                  _loc9_ = 0;
                  while(_loc9_ < param1[_loc7_].star)
                  {
                     _loc8_.push(true);
                     _loc9_++;
                  }
                  EqpData(_loc6_).strengthInfo = _loc8_;
               }
               _loc4_.setCellValue(_loc6_);
            }
            else
            {
               _loc10_ = {};
               _loc10_.id = param1[_loc7_].itemId;
               _loc10_.cash = param1[_loc7_].cash;
               _loc10_.cashBind = param1[_loc7_].cashBind;
               _loc10_.meso = param1[_loc7_].meso;
               _loc4_.setCompensatoryCellValue(_loc10_);
            }
            addChild(_loc4_);
            this.cells.push(_loc4_);
            _loc7_++;
         }
         if(_loc3_ > 14)
         {
            _loc11_ = Math.ceil(_loc3_ / 7);
            _loc12_ = 10 + _loc11_ * 42 - 2;
            this.draw(_loc12_);
         }
         this.setGetState(0);
         this.getBtn.addEventListener(MouseEvent.CLICK,this.__getCompensatory,false,0,true);
      }
   }
}

