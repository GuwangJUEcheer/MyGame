package com.mxw.data
{
   import com.mxw.data.utils.DataUtil;
   import flash.utils.ByteArray;
   
   public dynamic class CharSearchData implements ISerializable
   {
      
      public var charName:String;
      
      public var channelId:int;
      
      public var tagData:Object;
      
      public var charLevel:int;
      
      public var banghuiName:String;
      
      public var charId:int;
      
      public var jobId:int;
      
      public var charTitle:String;
      
      public var banghuiId:int;
      
      public function CharSearchData()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.channelId = param1.readInt();
         this.charId = param1.readInt();
         this.charLevel = param1.readInt();
         this.jobId = param1.readInt();
         this.charName = param1.readUTF();
         this.banghuiId = param1.readInt();
         this.banghuiName = param1.readUTF();
         this.charTitle = param1.readUTF();
         this.tagData = DataUtil.readBufferAsObject(param1);
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

