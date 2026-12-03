package com.mxw.data.kuafucharge
{
   public class ChargeRankInfo
   {
      
      public var prizes:Array;
      
      public var server:String;
      
      public var name:String;
      
      public var userId:int;
      
      public var jifen:int;
      
      public var rank:int;
      
      public function ChargeRankInfo()
      {
         super();
      }
      
      public function decodeName(param1:String) : void
      {
         var _loc2_:int = param1.lastIndexOf("]");
         this.server = param1.substring(0,_loc2_);
         this.name = param1.substr(_loc2_);
      }
   }
}

