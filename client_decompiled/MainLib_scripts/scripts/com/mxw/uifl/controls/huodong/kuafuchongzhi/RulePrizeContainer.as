package com.mxw.uifl.controls.huodong.kuafuchongzhi
{
   import com.mxw.common.tools.LangUtil;
   import com.mxw.data.kuafucharge.ItemInfo;
   import flash.display.Sprite;
   
   public class RulePrizeContainer extends Sprite
   {
      
      private var _cells:Array;
      
      private var _data:Array;
      
      public function RulePrizeContainer()
      {
         var _loc3_:RulePrizeInfo = null;
         var _loc4_:uint = 0;
         var _loc5_:uint = 0;
         var _loc6_:ItemInfo = null;
         super();
         this._data = [];
         var _loc1_:Array = LangUtil.get("KUAFUCHARGE_RULE_RANK_PRIZE").split("#");
         var _loc2_:uint = 0;
         while(_loc2_ < _loc1_.length)
         {
            _loc3_ = new RulePrizeInfo();
            _loc3_.rank = _loc1_[_loc2_];
            _loc3_.prizes = [];
            _loc3_.zdPrizes = [];
            _loc4_ = 0;
            while(_loc4_ < 9)
            {
               _loc6_ = new ItemInfo();
               _loc6_.itemid = 4000006;
               _loc6_.count = 10;
               _loc3_.prizes.push(_loc6_);
               _loc4_++;
            }
            _loc5_ = 0;
            while(_loc5_ < 2)
            {
               _loc6_ = new ItemInfo();
               _loc6_.itemid = 4000006;
               _loc6_.count = 9;
               _loc3_.zdPrizes.push(_loc6_);
               _loc5_++;
            }
            this._data.push(_loc3_);
            _loc2_++;
         }
         this.updateView();
      }
      
      public function destroy() : void
      {
         var _loc1_:RulePrizeCell = null;
         for each(_loc1_ in this._cells)
         {
            _loc1_.destroy();
            removeChild(_loc1_);
         }
      }
      
      private function updateView() : void
      {
         var _loc2_:RulePrizeCell = null;
         this._cells = [];
         var _loc1_:uint = 0;
         while(_loc1_ < this._data.length)
         {
            _loc2_ = new RulePrizeCell();
            _loc2_.updateView(this._data[_loc1_]);
            _loc2_.y = _loc1_ * 50;
            addChild(_loc2_);
            this._cells.push(_loc2_);
            _loc1_++;
         }
      }
   }
}

