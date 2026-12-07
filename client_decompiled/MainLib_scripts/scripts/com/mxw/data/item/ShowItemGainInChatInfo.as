package com.mxw.data.item
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class ShowItemGainInChatInfo implements ISerializable
   {
      
      public var characterid:int;
      
      public var tipsInfo:String;
      
      public var specialeffect:int;
      
      public var wzpath:String;
      
      public var wzinfo:int;
      
      public var skilllevel:int;
      
      public var effect:int;
      
      public var petindex:int;
      
      public var berserk:int;
      
      public var info_type:int;
      
      public var skillid:int;
      
      public var itemid:int;
      
      public var wzeffect:int;
      
      public function ShowItemGainInChatInfo()
      {
         super();
         this.info_type = 0;
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("ShowItemGainInChatInfo::encode not implemented");
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.info_type = param1.readByte();
         switch(this.info_type)
         {
            case 0:
               this.effect = param1.readByte();
               this.skillid = param1.readInt();
               this.skilllevel = param1.readByte();
               this.berserk = param1.readByte();
               break;
            case 1:
               this.characterid = param1.readInt();
               this.itemid = param1.readInt();
               break;
            case 2:
               this.petindex = param1.readByte();
               break;
            case 3:
               break;
            case 4:
               this.specialeffect = param1.readByte();
               break;
            case 5:
               break;
            case 6:
               this.tipsInfo = param1.readUTF();
               break;
            case 7:
               this.wzeffect = param1.readByte();
               this.wzpath = param1.readUTF();
               this.wzinfo = param1.readInt();
               break;
            default:
               throw new Error("SHOW_ITEM_GAIN_INCHAT invalid info_type");
         }
      }
   }
}

