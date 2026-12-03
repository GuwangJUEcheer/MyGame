package com.mxw.uifl.controls.pet
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   
   public class PetManager
   {
      
      public var showUseWindow:Boolean = true;
      
      public var skills:Array = [127,128,125,124,129,130,131,123,126];
      
      public var petID:Array = [405,406,401,402,407,408,409,403,404];
      
      public function PetManager()
      {
         super();
      }
      
      public static function getInstance() : PetManager
      {
         return InstanceManager.createSingletonInstance(PetManager);
      }
      
      public function isWeiShouPet(param1:int) : Boolean
      {
         var _loc2_:Boolean = false;
         if(this.petID.indexOf(param1) != -1)
         {
            _loc2_ = true;
         }
         return _loc2_;
      }
      
      public function requestRongHun(param1:Number, param2:int) : void
      {
         API.client.requestRongHun(param1,param2);
      }
      
      public function isWeiShouSkill(param1:int) : Boolean
      {
         var _loc2_:Boolean = false;
         if(this.skills.indexOf(param1) != -1)
         {
            _loc2_ = true;
         }
         return _loc2_;
      }
   }
}

