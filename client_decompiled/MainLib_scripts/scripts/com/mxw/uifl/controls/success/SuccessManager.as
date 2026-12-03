package com.mxw.uifl.controls.success
{
   import com.mxw.common.gameCommon.managers.InstanceManager;
   
   public class SuccessManager
   {
      
      public var currItemID:int = -1;
      
      public function SuccessManager()
      {
         super();
      }
      
      public static function getInstance() : SuccessManager
      {
         return InstanceManager.createSingletonInstance(SuccessManager);
      }
   }
}

