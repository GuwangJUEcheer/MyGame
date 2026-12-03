package com.mxw.uifl.controls.juedou
{
   public class PrizeInfo
   {
      
      public var reqStage:int;
      
      public var prizes:Array;
      
      public var desc:String;
      
      public var type:String;
      
      public var id:int;
      
      public var curStage:int;
      
      public function PrizeInfo()
      {
         super();
      }
      
      public function decoedPrize(param1:String) : void
      {
         var _loc3_:String = null;
         var _loc4_:Array = null;
         var _loc5_:PrizeItemInfo = null;
         this.prizes = [];
         var _loc2_:Array = param1.split(";");
         for each(_loc3_ in _loc2_)
         {
            _loc4_ = _loc3_.split(",");
            _loc5_ = new PrizeItemInfo();
            _loc5_.itemid = _loc4_[0];
            _loc5_.count = _loc4_[1];
            this.prizes.push(_loc5_);
         }
      }
   }
}

