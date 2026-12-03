package com.mxw.common.gameCommon.storage
{
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import flash.net.SharedObject;
   
   public class LocalStorageInternal
   {
      
      public function LocalStorageInternal()
      {
         super();
      }
      
      public static function getInstance() : LocalStorageInternal
      {
         return InstanceManager.createSingletonInstance(LocalStorageInternal);
      }
      
      public function read(param1:String) : Object
      {
         var obj:Object = null;
         var so:SharedObject = null;
         var name:String = param1;
         try
         {
            so = SharedObject.getLocal(name,"/");
            obj = so.data.obj;
            so.close();
         }
         catch(e:Error)
         {
         }
         if(obj == null)
         {
            return new Object();
         }
         return obj;
      }
      
      public function write(param1:String, param2:Object, param3:uint = 0) : void
      {
         var so:SharedObject = null;
         var name:String = param1;
         var obj:Object = param2;
         var minDiskSpace:uint = param3;
         try
         {
            so = SharedObject.getLocal(name,"/");
            so.data.obj = obj;
            so.flush(minDiskSpace);
            so.close();
         }
         catch(e:Error)
         {
         }
      }
   }
}

