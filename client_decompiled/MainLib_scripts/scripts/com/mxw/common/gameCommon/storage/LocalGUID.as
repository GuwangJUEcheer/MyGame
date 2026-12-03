package com.mxw.common.gameCommon.storage
{
   public class LocalGUID
   {
      
      private static var macAddress:String;
      
      public function LocalGUID()
      {
         super();
      }
      
      public static function getMacAddress() : String
      {
         if(macAddress)
         {
            return macAddress;
         }
         var _loc1_:Object = LocalStorageInternal.getInstance().read("hysjLocal");
         if(_loc1_ == null)
         {
            _loc1_ = new Object();
         }
         if(_loc1_.hasOwnProperty("macAddress"))
         {
            macAddress = _loc1_["macAddress"] as String;
         }
         else
         {
            macAddress = GUID.create();
            _loc1_.macAddress = macAddress;
            LocalStorageInternal.getInstance().write("hysjLocal",_loc1_);
         }
         return macAddress;
      }
   }
}

