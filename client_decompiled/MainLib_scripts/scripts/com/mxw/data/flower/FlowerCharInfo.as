package com.mxw.data.flower
{
   import flash.utils.ByteArray;
   
   public class FlowerCharInfo
   {
      
      public var youhaodu:int;
      
      public var flowerInfo:Array = [];
      
      public var count:int;
      
      public var flowerDayLogInfo:Array = [];
      
      public var totalFlowers:int;
      
      public var weeklyFlowers:int;
      
      public var face:int;
      
      public var cid:int;
      
      public function FlowerCharInfo()
      {
         super();
      }
      
      private function checkExist(param1:FlowerSenderInfo, param2:Array) : Boolean
      {
         var _loc4_:FlowerSenderInfo = null;
         var _loc3_:Boolean = false;
         for each(_loc4_ in param2)
         {
            if(_loc4_.senderId == param1.senderId && _loc4_.senderName == param1.senderName)
            {
               _loc3_ = true;
            }
         }
         return _loc3_;
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc4_:FlowerSenderInfo = null;
         var _loc5_:FlowerInfo = null;
         this.cid = param1.readInt();
         if(this.cid < 0)
         {
            return;
         }
         this.face = param1.readInt();
         this.youhaodu = param1.readInt();
         this.totalFlowers = param1.readInt();
         this.weeklyFlowers = param1.readInt();
         this.flowerDayLogInfo = [];
         var _loc2_:int = this.count = param1.readInt();
         var _loc3_:uint = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = new FlowerSenderInfo();
            _loc4_.senderName = param1.readUTF();
            _loc4_.senderId = param1.readInt();
            _loc4_.count = param1.readInt();
            _loc4_.sendTime = param1.readInt();
            _loc4_.face = param1.readInt();
            _loc4_.job = param1.readInt();
            _loc4_.level = param1.readInt();
            _loc4_.flowerid = param1.readInt();
            if(!this.checkExist(_loc4_,this.flowerDayLogInfo))
            {
               this.flowerDayLogInfo.push(_loc4_);
            }
            _loc3_++;
         }
         this.flowerDayLogInfo.sortOn("sendTime",Array.NUMERIC);
         this.flowerInfo = [];
         _loc2_ = param1.readInt();
         _loc3_ = 0;
         while(_loc3_ < _loc2_)
         {
            _loc5_ = new FlowerInfo();
            _loc5_.count = param1.readInt();
            _loc5_.exp = param1.readDouble();
            _loc5_.cost = param1.readInt();
            _loc5_.youhaodu = param1.readInt();
            _loc5_.type = param1.readInt();
            _loc5_.flowerid = param1.readInt();
            this.flowerInfo.push(_loc5_);
            _loc3_++;
         }
         this.flowerInfo.sortOn("youhaodu",Array.NUMERIC);
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

