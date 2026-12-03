package com.mxw.uifl.controls.muyedazhan
{
   import com.mxw.common.gameCommon.managers.InstanceManager;
   
   public class SelfZhanDouInfo
   {
      
      public var jifen:int;
      
      public var killCnt:int;
      
      public var rank:int;
      
      public var exp:int;
      
      public var money:int;
      
      public function SelfZhanDouInfo()
      {
         super();
      }
      
      public static function getInstance() : SelfZhanDouInfo
      {
         return InstanceManager.createSingletonInstance(SelfZhanDouInfo);
      }
   }
}

