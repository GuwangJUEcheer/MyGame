package com.mxw.uifl.controls.prize
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class PrizeCompensatoryPane extends Sprite
   {
      
      private var _cellPane:Sprite;
      
      public var tipTF:MLabel;
      
      public var background:Sprite;
      
      private var cellIndex:int;
      
      private var cells:Array;
      
      public function PrizeCompensatoryPane()
      {
         super();
         this.init();
      }
      
      public function setIconData() : void
      {
         this.cellIndex = 0;
         addEventListener(Event.ENTER_FRAME,this.__onEnterFrame);
      }
      
      public function setData(param1:Object) : void
      {
         var _loc2_:PrizeCompensatoryPaneCell = null;
         var _loc4_:* = undefined;
         if(this.checkValue(param1))
         {
            if(Boolean(this.tipTF) && contains(this.tipTF))
            {
               removeChild(this.tipTF);
            }
         }
         else if(!this.tipTF)
         {
            this.createTip();
         }
         this.removeData();
         var _loc3_:int = 2;
         for(_loc4_ in param1.activities)
         {
            _loc2_ = new PrizeCompensatoryPaneCell();
            _loc2_.y = _loc3_;
            _loc2_.setData(param1.activities[_loc4_],int(_loc4_));
            this._cellPane.addChild(_loc2_);
            this.cells.push(_loc2_);
            _loc3_ += _loc2_.height;
         }
         this.background.height = _loc3_;
         if(this.cells.length > 0)
         {
            this.background.visible = true;
            this.setIconData();
         }
         else
         {
            this.background.visible = false;
         }
      }
      
      private function __onEnterFrame(param1:Event) : void
      {
         if(this.cellIndex < this.cells.length)
         {
            this.cells[this.cellIndex].setIconData();
            ++this.cellIndex;
         }
         else
         {
            removeEventListener(Event.ENTER_FRAME,this.__onEnterFrame);
         }
      }
      
      private function removeData() : void
      {
         var _loc1_:PrizeCompensatoryPaneCell = null;
         for each(_loc1_ in this.cells)
         {
            if(this._cellPane.contains(_loc1_))
            {
               this._cellPane.removeChild(_loc1_);
            }
         }
         this.cells = [];
      }
      
      private function init() : void
      {
         this.cells = [];
         this.background = new MPane_background();
         this.background.width = 435;
         addChild(this.background);
         this.background.visible = false;
         this._cellPane = new Sprite();
         addChild(this._cellPane);
         this.createTip();
      }
      
      private function checkValue(param1:Object) : Boolean
      {
         var _loc2_:* = undefined;
         for(_loc2_ in param1.activities)
         {
            if(param1.activities[_loc2_])
            {
               return true;
            }
         }
         return false;
      }
      
      public function setGetState(param1:int) : void
      {
         var _loc2_:PrizeUpgradePaneCell = null;
         for each(_loc2_ in this.cells)
         {
            _loc2_.setGetState(param1);
         }
      }
      
      private function createTip() : void
      {
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.align = TextFormatAlign.CENTER;
         _loc1_.color = UIConfig.UI_BLUE;
         _loc1_.bold = true;
         _loc1_.size = 14;
         _loc1_.letterSpacing = 15;
         this.tipTF = new MGlowLabel();
         this.tipTF.textFormat = _loc1_;
         this.tipTF.text = CN.ZHANWU_JIANGLI;
         this.tipTF.x = (width - this.tipTF.width >> 1) + 20;
         this.tipTF.y = 330 - this.tipTF.height >> 1;
         addChild(this.tipTF);
      }
   }
}

