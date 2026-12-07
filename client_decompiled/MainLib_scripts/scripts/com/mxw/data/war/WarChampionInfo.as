package com.mxw.data.war
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public dynamic class WarChampionInfo implements ISerializable
   {
      
      public var level:int = 0;
      
      public var world_id:int = 0;
      
      public var lianyun_name:String = null;
      
      public var name:String = null;
      
      public var war_channel_id:int = 0;
      
      public var character_id:int = 0;
      
      public var lianyun_id:int = 0;
      
      public var win_prob:int = 0;
      
      public var fame:int = 0;
      
      public function WarChampionInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.war_channel_id = param1.readInt();
         this.character_id = param1.readInt();
         this.lianyun_id = param1.readInt();
         this.lianyun_name = param1.readUTF();
         this.world_id = param1.readInt();
         this.name = param1.readUTF();
         this.level = param1.readInt();
         this.win_prob = param1.readInt();
         this.fame = param1.readInt();
      }
      
      public function encode(param1:ByteArray) : void
      {
      }
   }
}

