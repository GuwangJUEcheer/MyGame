package com.mxw.net.client.handlers.channel
{
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.data.attribute.LingQiFuJiaAttInfo;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class LingEquipProcessor extends AbstractProcessor
   {
      
      public static var current:LingEquipProcessor;
      
      public static var mirrorItemId:int = 0;
      
      public static var mainItemId:int = 0;
      
      public static var subItemIds:Array = [0,0,0,0];
      
      public static var subBag:Array = [];
      
      public static var onSubData:Function;
      
      public function LingEquipProcessor()
      {
         super();
      }
      
      public static function getInstance() : LingEquipProcessor
      {
         return InstanceManager.createSingletonInstance(LingEquipProcessor);
      }
      
      private function onLingEquipLingHuaResult(param1:ByteArray) : void
      {
         var success:int = 0;
         var i:int = 0;
         var plusSize:int = 0;
         var plusAttrList:Array = null;
         var lingQiPlus:LingQiFuJiaAttInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            success = bytes.readInt();
            i = 0;
            plusSize = bytes.readInt();
            plusAttrList = new Array();
            i = 0;
            while(i < plusSize)
            {
               lingQiPlus = new LingQiFuJiaAttInfo();
               lingQiPlus.subAttrType = bytes.readInt();
               lingQiPlus.subArrtValue = bytes.readInt();
               plusAttrList.push(lingQiPlus);
               i++;
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onLingEquipLingHuaResult(success,plusAttrList);
         }
      }
      
      public function requestLingEquipHeCheng() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(3);
         _loc1_.writeInt(0);
         _loc1_.writeInt(0);
         sendPacket(SendOpCodes.LING,_loc1_);
      }
      
      private function handleLingEquipOperationResult(param1:ByteArray) : void
      {
         var cmd:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            cmd = int(bytes.readUnsignedByte());
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         switch(cmd)
         {
            case 0:
               this.onLingEquipKaiGuangResult(bytes);
               break;
            case 1:
               this.onLingEquipLingHuaResult(bytes);
               break;
            case 2:
               this.onLingEquipWashUpResult(bytes);
               break;
            case 3:
               this.onLingEquipHeChengResult(bytes);
               break;
            case 4:
               this.onLingFaceListResult(bytes);
               break;
            case 5:
               this.onLingChangeFaceResult(bytes);
               break;
            case 6:
               this.onLingChangeColorResult(bytes);
         }
      }
      
      public function requestLingEquipLingHua(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(1);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.LING,_loc3_);
      }
      
      public function requestLingEquipKaiGuang(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(0);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.LING,_loc3_);
      }
      
      public function requestLingEquipWashUp(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(2);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.LING,_loc3_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.LING,this.handleLingEquipOperationResult)];
      }
      
      public function onLingEquipKaiGuangResult(param1:ByteArray) : void
      {
         var success:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            success = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onLingEquipKaiGuangResult(success);
         }
      }
      
      private function onLingEquipWashUpResult(param1:ByteArray) : void
      {
         var success:int = 0;
         var upValue:int = 0;
         var i:int = 0;
         var plusSize:int = 0;
         var plusAttrList:Array = null;
         var lingQiPlus:LingQiFuJiaAttInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            success = bytes.readInt();
            upValue = bytes.readInt();
            i = 0;
            plusSize = bytes.readInt();
            plusAttrList = new Array();
            i = 0;
            while(i < plusSize)
            {
               lingQiPlus = new LingQiFuJiaAttInfo();
               lingQiPlus.subAttrType = bytes.readInt();
               lingQiPlus.subArrtValue = bytes.readInt();
               plusAttrList.push(lingQiPlus);
               i++;
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onLingEquipWashUpResult(success,upValue,plusAttrList);
         }
      }
      
      private function onLingEquipHeChengResult(param1:ByteArray) : void
      {
         var success:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            success = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onLingEquipHeChengResult(success);
         }
      }
      
      public function requestLingQiFaceList() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(4);
         sendPacket(SendOpCodes.LING,_loc1_);
      }
      
      public function requestLingQiSubEquip(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(7);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.LING,_loc3_);
      }
      
      public function requestLingQiSubUnequip(param1:int) : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(8);
         _loc1_.writeInt(param1);
         sendPacket(SendOpCodes.LING,_loc1_);
      }
      
      public function requestChangeLingQiFace(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(5);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.LING,_loc2_);
      }
      
      public function requestChangeLingQiColor(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(6);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.LING,_loc2_);
      }
      
      private function onLingFaceListResult(param1:ByteArray) : void
      {
         var count:int = 0;
         var i:int = 0;
         var faceList:Array = null;
         var faceId:int = 0;
         var requiredStage:int = 0;
         var unlocked:int = 0;
         var nameLen:int = 0;
         var name:String = null;
         var colorCount:int = 0;
         var colorList:Array = null;
         var colorId:int = 0;
         var redMul:Number = 0;
         var greenMul:Number = 0;
         var blueMul:Number = 0;
         var alphaMul:Number = 0;
         var redOffset:int = 0;
         var greenOffset:int = 0;
         var blueOffset:int = 0;
         var alphaOffset:int = 0;
         var subCount:int = 0;
         var j:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            count = bytes.readInt();
            faceList = new Array();
            i = 0;
            while(i < count)
            {
               faceId = bytes.readInt();
               requiredStage = bytes.readInt();
               unlocked = int(bytes.readUnsignedByte());
               nameLen = int(bytes.readUnsignedShort());
               name = bytes.readUTFBytes(nameLen);
               faceList.push({
                  "faceId":faceId,
                  "requiredStage":requiredStage,
                  "unlocked":unlocked == 1,
                  "name":name
               });
               i++;
            }
            colorCount = bytes.readInt();
            colorList = new Array();
            i = 0;
            while(i < colorCount)
            {
               colorId = bytes.readInt();
               nameLen = int(bytes.readUnsignedShort());
               name = bytes.readUTFBytes(nameLen);
               redMul = bytes.readFloat();
               greenMul = bytes.readFloat();
               blueMul = bytes.readFloat();
               alphaMul = bytes.readFloat();
               redOffset = bytes.readInt();
               greenOffset = bytes.readInt();
               blueOffset = bytes.readInt();
               alphaOffset = bytes.readInt();
               colorList.push({
                  "colorId":colorId,
                  "id":colorId,
                  "name":name,
                  "redMul":redMul,
                  "greenMul":greenMul,
                  "blueMul":blueMul,
                  "alphaMul":alphaMul,
                  "redOffset":redOffset,
                  "greenOffset":greenOffset,
                  "blueOffset":blueOffset,
                  "alphaOffset":alphaOffset
               });
               i++;
            }
            current = this;
            mirrorItemId = 0;
            mainItemId = 0;
            subItemIds = [0,0,0,0];
            subBag = [];
            if(bytes.bytesAvailable >= 28)
            {
               mirrorItemId = bytes.readInt();
               mainItemId = bytes.readInt();
               subItemIds = [bytes.readInt(),bytes.readInt(),bytes.readInt(),bytes.readInt()];
               subCount = bytes.readInt();
               j = 0;
               while(j < subCount)
               {
                  subBag.push({
                     "slot":bytes.readInt(),
                     "itemId":bytes.readInt()
                  });
                  j++;
               }
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(onSubData != null)
         {
            onSubData();
         }
      }
      
      private function onLingChangeFaceResult(param1:ByteArray) : void
      {
         var success:int = 0;
         var faceId:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            success = bytes.readInt();
            faceId = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onLingChangeFaceResult(success,faceId);
         }
      }
      
      private function onLingChangeColorResult(param1:ByteArray) : void
      {
         var success:int = 0;
         var colorId:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            success = bytes.readInt();
            colorId = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onLingChangeColorResult(success,colorId);
         }
      }
   }
}

