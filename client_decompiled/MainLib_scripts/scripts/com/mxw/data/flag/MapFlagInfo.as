package com.mxw.data.flag
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public dynamic class MapFlagInfo implements ISerializable
   {
      
      public var y:int = 0;
      
      public var bang_id:int = 0;
      
      public var channel:int = 0;
      
      public var flag_color:int = 0;
      
      public var flag_maxhp:int = 0;
      
      public var flag_style:int = 0;
      
      public var bangName:String = null;
      
      public var map_id:int = 0;
      
      public var flag_level:int = 0;
      
      public var x:int = 0;
      
      public var flag_hp:int = 0;
      
      public var flag_name:String = null;
      
      public function MapFlagInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.map_id = param1.readInt();
         this.x = param1.readInt();
         this.y = param1.readInt();
         this.channel = param1.readInt();
         this.bang_id = param1.readInt();
         this.bangName = param1.readUTF();
         this.flag_hp = param1.readInt();
         this.flag_maxhp = param1.readInt();
         this.flag_level = param1.readInt();
         this.flag_style = param1.readInt();
         this.flag_color = param1.readInt();
         this.flag_name = param1.readUTF();
      }
   }
}

