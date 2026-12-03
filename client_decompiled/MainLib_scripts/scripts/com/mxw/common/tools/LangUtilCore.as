package com.mxw.common.tools
{
   import mx.resources.IResourceManager;
   import mx.resources.ResourceManager;
   
   public class LangUtilCore
   {
      
      private static var _resource:IResourceManager;
      
      public function LangUtilCore()
      {
         super();
      }
      
      public static function getInstance() : IResourceManager
      {
         if(_resource == null)
         {
            _resource = ResourceManager.getInstance();
         }
         return _resource;
      }
      
      public static function get(param1:String) : String
      {
         var s:String = null;
         var value:String = param1;
         try
         {
            s = LangUtilCore.getInstance().getString("core",value);
            if(s != null)
            {
               return s;
            }
            return value;
         }
         catch(e:*)
         {
         }
         return value;
      }
   }
}

