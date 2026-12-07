package com.mxw.data.pk
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class PkCandidate implements ISerializable
   {
      
      public var def:int = 0;
      
      public var pkLevel:int = 0;
      
      public var name:String = null;
      
      public var avd:int = 0;
      
      public var wlkspeed:int = 0;
      
      public var charId:int = 0;
      
      public var bsk:int = 0;
      
      public var face:int = 0;
      
      public var atk:int = 0;
      
      public var playerLevel:int = 0;
      
      public var atkspeed:int = 0;
      
      public var inBattle:Boolean = false;
      
      public function PkCandidate()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         param1.writeInt(this.charId);
         param1.writeInt(this.pkLevel);
         param1.writeInt(this.face);
         param1.writeInt(this.playerLevel);
         if(this.name == null)
         {
            param1.writeUTF("");
         }
         else
         {
            param1.writeUTF(this.name);
         }
         param1.writeByte(this.inBattle ? 1 : 0);
         param1.writeInt(this.atk);
         param1.writeInt(this.def);
         param1.writeInt(this.bsk);
         param1.writeInt(this.avd);
         param1.writeInt(this.atkspeed);
         param1.writeInt(this.wlkspeed);
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.charId = param1.readInt();
         this.pkLevel = param1.readInt();
         this.face = param1.readInt();
         this.playerLevel = param1.readInt();
         this.name = param1.readUTF();
         this.inBattle = param1.readByte() == 1;
         this.atk = param1.readInt();
         this.def = param1.readInt();
         this.bsk = param1.readInt();
         this.avd = param1.readInt();
         this.atkspeed = param1.readInt();
         this.wlkspeed = param1.readInt();
      }
   }
}

