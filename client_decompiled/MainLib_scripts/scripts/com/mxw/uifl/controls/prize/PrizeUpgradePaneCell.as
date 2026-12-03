package com.mxw.uifl.controls.prize
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   public class PrizeUpgradePaneCell extends Sprite
   {
      
      private var _data:Object;
      
      private var cells:Array;
      
      public var giftGrid:Sprite;
      
      private var cellIndex:int;
      
      public var selectedFrame:Sprite;
      
      public var loadedIcon:Boolean;
      
      public var giftNameText:TextField;
      
      public var statsText:TextField;
      
      public var background:Sprite;
      
      public function PrizeUpgradePaneCell()
      {
         super();
         this.init();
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
            this.loadedIcon = true;
         }
      }
      
      private function __onMouseOver(param1:MouseEvent) : void
      {
         addEventListener(MouseEvent.MOUSE_OUT,this.__onMouseOut,false,0,true);
         this.selectedFrame.visible = true;
      }
      
      public function setGetState(param1:int) : void
      {
         var _loc2_:Boolean = this._data.level < param1 || param1 == -1;
         this.statsText.textColor = _loc2_ ? UIConfig.UI_GREEN : UIConfig.UI_WHITE;
         this.statsText.text = _loc2_ ? CN.PRIZE_GETED : CN.PRIZE_UNGETED;
      }
      
      private function init() : void
      {
         this.selectedFrame.visible = false;
         addEventListener(MouseEvent.MOUSE_OVER,this.__onMouseOver,false,0,true);
      }
      
      public function setData(param1:Object) : void
      {
         var _loc3_:PrizeItemCell = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         this._data = param1;
         this.cells = [];
         this.giftNameText.text = param1.level + CN.PRIZE_UPGRADEPANE_CELL_LIBAO;
         var _loc2_:int = int(param1.items.length);
         var _loc4_:int = this.giftNameText.x + this.giftNameText.width + 5;
         _loc5_ = 0;
         while(_loc5_ < _loc2_)
         {
            _loc3_ = new PrizeItemCell();
            _loc3_.x = _loc4_ + (_loc3_.width + 2) * (_loc5_ % 7);
            _loc3_.y = 5 + (_loc3_.height + 2) * Math.floor(_loc5_ / 7);
            _loc3_.setCellValue(param1.items[_loc5_]);
            addChild(_loc3_);
            this.cells.push(_loc3_);
            _loc5_++;
         }
         if(_loc2_ > 14)
         {
            _loc6_ = Math.ceil(_loc2_ / 7);
            _loc7_ = 10 + _loc6_ * 42 - 2;
            this.background.height = this.selectedFrame.height = _loc7_;
         }
         this.setGetState(0);
      }
   }
}

