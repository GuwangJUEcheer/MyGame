package com.mxw.common.tools
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.data.enums.CocoJob;
   
   public class JobTool
   {
      
      public function JobTool()
      {
         super();
      }
      
      public static function getJobString(param1:int, param2:String = "name") : String
      {
         var _loc3_:Array = null;
         if(param2 == "name")
         {
            return getJobName(param1);
         }
         _loc3_ = ["StringTool: job",param1,param2];
         return _loc3_.join("_");
      }
      
      public static function getJobName(param1:int) : String
      {
         switch(param1)
         {
            case CocoJob.NINJA_FIRE:
               return CN.JOB_FIRE_NAME;
            case CocoJob.NINJA_WATER:
               return CN.JOB_WATER_NAME;
            case CocoJob.NINJA_LIGHTING:
               return CN.JOB_LIGHTING_NAME;
            case CocoJob.NINJA_WIND:
               return CN.JOB_WIND_NAME;
            case CocoJob.NINJA_EARTH:
               return CN.JOB_EARTHE_NAME;
            default:
               return "";
         }
      }
   }
}

