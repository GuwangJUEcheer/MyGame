package com.mxw.data.quest
{
   import com.mxw.data.ISerializable;
   import com.mxw.data.utils.DataUtil;
   import flash.utils.ByteArray;
   
   public class QuestStatusInfo implements ISerializable
   {
      
      public var dynamicData:Object = {};
      
      public var data:Object = {};
      
      public var status:int;
      
      public var finishCount:int = 0;
      
      public var questId:int;
      
      public var loopId:int = 0;
      
      public function QuestStatusInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.questId = param1.readInt();
         this.status = param1.readByte();
         this.data = DataUtil.readBufferAsObject(param1);
         this.loopId = param1.readShort();
         if(this.loopId > 0)
         {
            this.dynamicData = DataUtil.readBufferAsObject(param1);
            this.finishCount = param1.readShort();
         }
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

