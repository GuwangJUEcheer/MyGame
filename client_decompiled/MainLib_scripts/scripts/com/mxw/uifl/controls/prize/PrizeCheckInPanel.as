package com.mxw.uifl.controls.prize
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MUIComponent;
   
   public class PrizeCheckInPanel extends MUIComponent
   {
      
      private var cells:Array;
      
      private var _accumulateDays:int;
      
      private var contentLabel:MLabel;
      
      private var dataCountLabel:MLabel;
      
      public function PrizeCheckInPanel()
      {
         super();
      }
      
      public function onCheckInSucess() : void
      {
         this.cells[this._accumulateDays].showIconFlyAnimation();
      }
      
      override protected function createChildren() : void
      {
         var _loc2_:PrizeCheckInCell = null;
         setSize(432,317);
         this.cells = [];
         this.dataCountLabel = new MGlowLabel();
         this.dataCountLabel.adjustContent = false;
         this.dataCountLabel.width = 235;
         this.dataCountLabel.color = 16565145;
         this.dataCountLabel.setPosition(12,1);
         addChild(this.dataCountLabel);
         this.contentLabel = new MGlowLabel();
         this.contentLabel.adjustContent = false;
         this.contentLabel.width = 190;
         this.contentLabel.color = 16565145;
         this.contentLabel.setPosition(229,1);
         addChild(this.contentLabel);
         this.dataCountLabel.text = CN.PRIZE_LOGIN_DATE_LABEL;
         this.contentLabel.text = CN.PRIZE_LOGIN_COTENT_LABEL;
         var _loc1_:int = 1;
         while(_loc1_ < 8)
         {
            _loc2_ = new PrizeCheckInCell(_loc1_);
            addChild(_loc2_);
            _loc2_.x = 6;
            _loc2_.y = 42 * (_loc1_ - 1) + 25;
            this.cells.push(_loc2_);
            _loc1_++;
         }
      }
      
      public function updateStatus(param1:int, param2:int) : void
      {
         var _loc3_:int = 0;
         var _loc5_:int = 0;
         this._accumulateDays = param2;
         var _loc4_:int = int(this.cells.length);
         if(param1 == 0)
         {
            _loc5_ = param2 + 1;
         }
         else
         {
            _loc5_ = param2;
         }
         var _loc6_:int = 1;
         while(_loc6_ <= _loc4_)
         {
            if(_loc6_ > _loc5_)
            {
               _loc3_ = PrizeCheckInCell.CANNOTCHECK;
            }
            else if(_loc6_ < _loc5_)
            {
               _loc3_ = PrizeCheckInCell.CHECKED;
            }
            else if(param1 == 0)
            {
               _loc3_ = PrizeCheckInCell.CANCHECK;
            }
            else
            {
               _loc3_ = PrizeCheckInCell.CHECKED;
            }
            this.cells[_loc6_ - 1].setStatus(_loc3_);
            _loc6_++;
         }
      }
   }
}

