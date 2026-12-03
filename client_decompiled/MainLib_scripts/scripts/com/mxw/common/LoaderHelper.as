package com.mxw.common
{
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import flash.display.Loader;
   import flash.system.LoaderContext;
   import flash.utils.ByteArray;
   
   public class LoaderHelper
   {
      
      private var cLibInit:*;
      
      private var helper:*;
      
      public function LoaderHelper()
      {
         super();
         this.cLibInit = InstanceManager.createSingletonInstance("cmodule.decoder.CLibInit");
         this.helper = this.cLibInit.init();
      }
      
      public static function getInstance() : LoaderHelper
      {
         return InstanceManager.createSingletonInstance(LoaderHelper);
      }
      
      public function helpToLoad(param1:ByteArray, param2:Loader, param3:LoaderContext) : void
      {
         if(this.helper)
         {
            this.helper.helpToLoad(param1,param2,param3);
         }
      }
      
      public function decodeData(param1:ByteArray) : ByteArray
      {
         if(this.helper)
         {
            return this.helper.decodeData(param1);
         }
         return null;
      }
   }
}

