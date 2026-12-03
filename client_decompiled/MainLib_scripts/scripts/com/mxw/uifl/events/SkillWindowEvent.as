package com.mxw.uifl.events
{
   import com.mxw.uifl.controls.skill.SkillCell;
   import flash.events.Event;
   
   public class SkillWindowEvent extends Event
   {
      
      public static const UI_SHOW_DETAIL:String = "showDetail";
      
      public static const STUDY:String = "skillWindowStudy";
      
      public static const UPGRADE:String = "skillWindowUpgrade";
      
      public static const UI_SELECT_CAN_STUDY_SKILL:String = "selectCanStudySkill";
      
      public var cell:SkillCell;
      
      public var data:Object;
      
      public var skillId:int;
      
      public function SkillWindowEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

