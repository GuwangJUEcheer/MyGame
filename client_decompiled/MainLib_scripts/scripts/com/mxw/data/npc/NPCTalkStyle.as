package com.mxw.data.npc
{
   import flash.utils.ByteArray;
   
   public class NPCTalkStyle extends NPCTalkBase
   {
      
      public var styles:Array = [];
      
      public function NPCTalkStyle()
      {
         super();
      }
      
      override public function decode(param1:ByteArray) : void
      {
         var _loc4_:int = 0;
         super.decode(param1);
         this.styles = [];
         var _loc2_:int = 0;
         _loc2_ = int(param1.readUnsignedByte());
         if(param1.bytesAvailable < _loc2_ * 4)
         {
            throw new Error("");
         }
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = param1.readInt();
            this.styles.push(_loc4_);
            _loc3_++;
         }
      }
   }
}

