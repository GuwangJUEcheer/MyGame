package com.mxw.data.chat
{
   import com.mxw.data.ISerializable;
   import com.mxw.data.utils.DataUtil;
   import flash.utils.ByteArray;
   
   public class ChatMessage implements ISerializable
   {
      
      public var charName:String = "";
      
      public var targetId:int = 0;
      
      public var charLevel:int = 0;
      
      public var charId:int = 0;
      
      public var tag:* = null;
      
      public var msgType:int = 0;
      
      public var targetCharType:int = 0;
      
      private var msgPositions:uint = 0;
      
      public var text:String = "";
      
      public var charType:int = 0;
      
      public var targetName:String = "";
      
      public function ChatMessage(param1:int = 0, param2:String = "", param3:String = "", param4:* = null)
      {
         super();
         this.msgType = param1;
         this.msgPositions = 0;
         this.text = param2;
         this.charName = param3;
         this.charId = 0;
         this.tag = param4;
      }
      
      public function encode(param1:ByteArray) : void
      {
         param1.writeByte(this.msgType);
         param1.writeUnsignedInt(this.msgPositions);
         param1.writeUTF(this.text);
         param1.writeUTF(this.charName);
         param1.writeInt(this.charId);
         DataUtil.writeObjectAsBuffer(param1,this.tag);
         param1.writeUTF(this.targetName);
         param1.writeInt(this.targetId);
         param1.writeInt(this.charType);
         param1.writeInt(this.targetCharType);
      }
      
      public function get positions() : Array
      {
         var _loc1_:Array = new Array();
         var _loc2_:uint = this.msgPositions;
         var _loc3_:uint = 1;
         while(_loc2_ > 0)
         {
            if((_loc2_ & 1) > 0)
            {
               _loc1_.push(_loc3_);
            }
            _loc3_ <<= 1;
            _loc2_ >>>= 1;
         }
         return _loc1_;
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.msgType = param1.readByte();
         this.msgPositions = param1.readUnsignedInt();
         this.text = param1.readUTF();
         this.charName = param1.readUTF();
         this.charId = param1.readInt();
         this.charLevel = param1.readInt();
         this.tag = DataUtil.readBufferAsObject(param1);
         this.targetName = param1.readUTF();
         this.targetId = param1.readInt();
         this.charType = param1.readInt();
         this.targetCharType = param1.readInt();
      }
   }
}

