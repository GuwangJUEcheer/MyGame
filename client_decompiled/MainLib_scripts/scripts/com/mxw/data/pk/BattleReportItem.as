package com.mxw.data.pk
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class BattleReportItem implements ISerializable
   {
      
      public var timeIntv:int = 0;
      
      public var loserName:String = null;
      
      public var winnerName:String = null;
      
      public var challenger:int = 0;
      
      public var resultPkLevel:int = 0;
      
      public var timeStamp:int = 0;
      
      public var loserId:int = 0;
      
      public var winnerId:int = 0;
      
      public function BattleReportItem()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.challenger = param1.readInt();
         this.winnerId = param1.readInt();
         this.winnerName = param1.readUTF();
         this.loserId = param1.readInt();
         this.loserName = param1.readUTF();
         this.timeStamp = param1.readInt();
         this.timeIntv = param1.readInt();
         this.resultPkLevel = param1.readInt();
      }
      
      public function encode(param1:ByteArray) : void
      {
         param1.writeInt(this.challenger);
         param1.writeInt(this.winnerId);
         if(this.winnerName == null)
         {
            param1.writeUTF("");
         }
         else
         {
            param1.writeUTF(this.winnerName);
         }
         param1.writeInt(this.loserId);
         if(this.loserName == null)
         {
            param1.writeUTF("");
         }
         else
         {
            param1.writeUTF(this.loserName);
         }
         param1.writeInt(this.timeStamp);
         param1.writeInt(this.timeIntv);
         param1.writeInt(this.resultPkLevel);
      }
   }
}

