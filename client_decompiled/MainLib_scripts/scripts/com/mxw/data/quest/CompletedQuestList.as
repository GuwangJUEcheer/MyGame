package com.mxw.data.quest
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class CompletedQuestList extends Array implements ISerializable
   {
      
      public function CompletedQuestList(param1:int = 0)
      {
         super(param1);
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc4_:CompletedQuest = null;
         var _loc2_:int = param1.readShort();
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = new CompletedQuest();
            _loc4_.decode(param1);
            this.push(_loc4_);
            _loc3_++;
         }
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

