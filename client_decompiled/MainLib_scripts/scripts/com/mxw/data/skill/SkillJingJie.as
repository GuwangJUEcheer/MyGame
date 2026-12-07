package com.mxw.data.skill
{
   public class SkillJingJie
   {
      
      public static const JINGJIE_1:int = 100;
      
      public static const JINGJIE_2:int = 250;
      
      public static const JINGJIE_3:int = 450;
      
      public static const JINGJIE_4:int = 700;
      
      public static const JINGJIE_5:int = 1000;
      
      public static const JINGJIE_6:int = 1400;
      
      public static const JINGJIE_7:int = 1900;
      
      public static const AryJingJie:Array = [JINGJIE_1,JINGJIE_2,JINGJIE_3,JINGJIE_4,JINGJIE_5,JINGJIE_6,JINGJIE_7];
      
      public function SkillJingJie()
      {
         super();
      }
      
      public static function getJingjie(param1:int) : int
      {
         var _loc2_:int = -1;
         var _loc3_:int = 0;
         while(_loc3_ < AryJingJie.length)
         {
            if(param1 < AryJingJie[_loc3_])
            {
               break;
            }
            _loc2_ = _loc3_;
            _loc3_++;
         }
         return _loc2_;
      }
   }
}

