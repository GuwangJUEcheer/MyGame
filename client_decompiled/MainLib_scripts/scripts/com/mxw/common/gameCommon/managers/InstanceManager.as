package com.mxw.common.gameCommon.managers
{
   import flash.system.ApplicationDomain;
   import flash.utils.Dictionary;
   import flash.utils.getDefinitionByName;
   
   public class InstanceManager
   {
      
      private static var instances:Dictionary = new Dictionary(true);
      
      public function InstanceManager()
      {
         super();
      }
      
      public static function hasUniqueInstance(param1:*, param2:*) : Boolean
      {
         if(param1 is String)
         {
            param1 = getClass(param1);
         }
         if(param1 is Class)
         {
            if(instances[param1] == null)
            {
               return false;
            }
            if(instances[param1][param2] == null)
            {
               return false;
            }
         }
         return true;
      }
      
      public static function createInstance(param1:*, param2:Array = null) : *
      {
         if(param1 is String)
         {
            param1 = getClass(param1);
         }
         if(param1 is Class)
         {
            if(param2 == null)
            {
               return new param1();
            }
            switch(param2.length)
            {
               case 0:
                  return new param1();
               case 1:
                  return new param1(param2[0]);
               case 2:
                  return new param1(param2[0],param2[1]);
               case 3:
                  return new param1(param2[0],param2[1],param2[2]);
               case 4:
                  return new param1(param2[0],param2[1],param2[2],param2[3]);
               case 5:
                  return new param1(param2[0],param2[1],param2[2],param2[3],param2[4]);
            }
         }
         return param1;
      }
      
      public static function createSingletonInstance(param1:*, param2:Array = null) : *
      {
         return createUniqueInstance(param1,"singleton",param2);
      }
      
      public static function createUniqueInstance(param1:*, param2:*, param3:Array = null) : *
      {
         if(param1 is String)
         {
            param1 = getClass(param1);
         }
         if(param1 is Class)
         {
            if(instances[param1] == null)
            {
               instances[param1] = new Dictionary(true);
            }
            if(instances[param1][param2] == null)
            {
               instances[param1][param2] = createInstance(param1,param3);
            }
            return instances[param1][param2];
         }
         return param1;
      }
      
      public static function getClass(param1:String) : Class
      {
         return ApplicationDomain.currentDomain.getDefinition(param1) as Class;
      }
   }
}

