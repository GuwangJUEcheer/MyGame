package com.mxw.data
{
   import com.mxw.data.utils.DataProtector;
   import com.mxw.data.utils.StringCodec;
   import flash.utils.ByteArray;
   
   public class CharacterStats implements ISerializable
   {
      
      public var name:String;
      
      public var fame:int;
      
      public var mapId:int;
      
      public var id:int;
      
      public var vip:Boolean;
      
      public var charType:int;
      
      public var job:int;
      
      public var gender:int;
      
      public var remainingAp:int;
      
      public var ap_PHY:int;
      
      public var ap_DEF:int;
      
      public var face:int;
      
      public var skinColor:int;
      
      public var ap_DEX:int;
      
      public var ap_ATK:int;
      
      public var hair:int;
      
      public var experience:Number;
      
      public var initSpX:int;
      
      public var initSpY:int;
      
      private var _dataProtector:DataProtector;
      
      public var crime:int;
      
      public var remainingSp:int;
      
      public var lingFace:int;
      
      public var lingQiColor:int = 0;
      
      public var shengwang:int;
      
      public var damageReflect:int;
      
      public var damageReduce:int;
      
      public var ignoreDef:int;
      
      public function CharacterStats()
      {
         super();
         this._dataProtector = new DataProtector(11);
         this.sec_wlkSpeed = 100;
         this.sec_atkSpeed = 160;
      }
      
      public function get level() : int
      {
         return this._dataProtector.readIndex(6);
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.id = param1.readInt();
         var _loc2_:StringCodec = new StringCodec();
         _loc2_.decode(param1);
         this.name = _loc2_.value;
         this.gender = param1.readUnsignedByte();
         this.skinColor = param1.readUnsignedByte();
         this.face = param1.readInt();
         this.hair = param1.readInt();
         this.level = param1.readUnsignedByte();
         this.job = param1.readUnsignedShort();
         this.ap_ATK = param1.readUnsignedShort();
         this.ap_DEF = param1.readUnsignedShort();
         this.ap_DEX = param1.readUnsignedShort();
         this.ap_PHY = param1.readUnsignedShort();
         this.hp = param1.readUnsignedShort();
         this.maxHp = param1.readUnsignedShort();
         this.mp = param1.readUnsignedShort();
         this.maxMp = param1.readUnsignedShort();
         this.remainingAp = param1.readUnsignedShort();
         this.remainingSp = param1.readUnsignedShort();
         this.experience = param1.readDouble();
         this.fame = param1.readUnsignedShort();
         this.mapId = param1.readInt();
         this.initSpX = param1.readShort();
         this.initSpY = param1.readShort();
         this.zq = param1.readInt();
         this.vip = param1.readBoolean();
         this.shengwang = param1.readInt();
         this.crime = param1.readInt();
         this.charType = param1.readInt();
         this.lingFace = param1.readInt();
         this.lingQiColor = param1.readInt();
         this.damageReflect = param1.readInt();
         this.damageReduce = param1.readInt();
         this.ignoreDef = param1.readInt();
      }
      
      public function set maxMp(param1:int) : void
      {
         this._dataProtector.writeIndex(10,param1);
      }
      
      public function set level(param1:int) : void
      {
         this._dataProtector.writeIndex(6,param1);
      }
      
      public function set sec_atkSpeed(param1:int) : void
      {
         this._dataProtector.writeIndex(5,param1);
      }
      
      public function get maxHp() : int
      {
         return this._dataProtector.readIndex(9);
      }
      
      public function get hp() : int
      {
         return this._dataProtector.readIndex(7);
      }
      
      public function set hp(param1:int) : void
      {
         this._dataProtector.writeIndex(7,param1);
      }
      
      public function set sec_bsk(param1:int) : void
      {
         this._dataProtector.writeIndex(2,param1);
      }
      
      public function get sec_def() : int
      {
         return this._dataProtector.readIndex(1);
      }
      
      public function set maxHp(param1:int) : void
      {
         this._dataProtector.writeIndex(9,param1);
      }
      
      public function get mp() : int
      {
         return this._dataProtector.readIndex(8);
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function get maxMp() : int
      {
         return this._dataProtector.readIndex(10);
      }
      
      public function checkMemory() : Boolean
      {
         return this._dataProtector.checkMemory();
      }
      
      public function get sec_atk() : int
      {
         return this._dataProtector.readIndex(0);
      }
      
      public function set sec_def(param1:int) : void
      {
         this._dataProtector.writeIndex(1,param1);
      }
      
      public function get zq() : int
      {
         return this._dataProtector.readIndex(11);
      }
      
      public function set sec_wlkSpeed(param1:int) : void
      {
         this._dataProtector.writeIndex(4,param1);
      }
      
      public function set sec_avd(param1:int) : void
      {
         this._dataProtector.writeIndex(3,param1);
      }
      
      public function set mp(param1:int) : void
      {
         this._dataProtector.writeIndex(8,param1);
      }
      
      public function get sec_bsk() : int
      {
         return this._dataProtector.readIndex(2);
      }
      
      public function set sec_atk(param1:int) : void
      {
         this._dataProtector.writeIndex(0,param1);
      }
      
      public function get sec_avd() : int
      {
         return this._dataProtector.readIndex(3);
      }
      
      public function get ce() : Boolean
      {
         return this._dataProtector.ce;
      }
      
      public function get sec_wlkSpeed() : int
      {
         return this._dataProtector.readIndex(4);
      }
      
      public function get sec_atkSpeed() : int
      {
         return this._dataProtector.readIndex(5);
      }
      
      public function set zq(param1:int) : void
      {
         this._dataProtector.writeIndex(11,param1);
      }
   }
}

