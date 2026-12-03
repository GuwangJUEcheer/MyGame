package com.mxw.data.war
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public dynamic class PlayerStatics implements ISerializable
   {
      
      public var everyMinuteZq:int;
      
      public var everyMinuteExp:int;
      
      public var beKilledCount:int;
      
      public var flagOccupated:int;
      
      public var killCount:int;
      
      public var fame:int;
      
      public var playerId:int;
      
      public var team:int;
      
      public var playName:String;
      
      public function PlayerStatics()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.team = param1.readInt();
         this.playerId = param1.readInt();
         this.playName = param1.readUTF();
         this.flagOccupated = param1.readInt();
         this.killCount = param1.readInt();
         this.beKilledCount = param1.readInt();
         this.everyMinuteExp = param1.readInt();
         this.everyMinuteZq = param1.readInt();
         this.fame = param1.readInt();
      }
      
      public function encode(param1:ByteArray) : void
      {
      }
   }
}

