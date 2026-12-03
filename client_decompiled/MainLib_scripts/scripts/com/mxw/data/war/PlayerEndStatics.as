package com.mxw.data.war
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public dynamic class PlayerEndStatics implements ISerializable
   {
      
      public var beKilledCount:int;
      
      public var killCount:int;
      
      public var todayZq:int;
      
      public var todayExp:int;
      
      public var thisMatchExp:int;
      
      public var thisMatchZq:int;
      
      public var playName:String;
      
      public var playerId:int;
      
      public var team:int;
      
      public var flagOccupated:int;
      
      public var todayFame:int;
      
      public var thisMatchFame:int;
      
      public function PlayerEndStatics()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.team = param1.readInt();
         this.playerId = param1.readInt();
         this.playName = param1.readUTF();
         this.flagOccupated = param1.readInt();
         this.killCount = param1.readInt();
         this.beKilledCount = param1.readInt();
         this.thisMatchExp = param1.readInt();
         this.thisMatchZq = param1.readInt();
         this.thisMatchFame = param1.readInt();
         this.todayExp = param1.readInt();
         this.todayZq = param1.readInt();
         this.todayFame = param1.readInt();
      }
   }
}

