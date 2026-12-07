package com.mxw.uifl.controls.skill
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtilUI;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.text.TextField;
   
   public class SkillStatesPane extends Sprite
   {
      
      private var _totalFloor:int;
      
      private var _renShuJingJie:DisplayObject;
      
      public var cell0:SkillStatesPaneCell;
      
      public var cell1:SkillStatesPaneCell;
      
      public var cell2:SkillStatesPaneCell;
      
      public var cell3:SkillStatesPaneCell;
      
      public var cell4:SkillStatesPaneCell;
      
      public var cell5:SkillStatesPaneCell;
      
      public var cell6:SkillStatesPaneCell;
      
      private var cells:Array;
      
      public var totalText:TextField;
      
      public function SkillStatesPane()
      {
         super();
         this.init();
      }
      
      public function updateData(param1:int) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         if(this._totalFloor != param1)
         {
            this._totalFloor = param1;
            _loc2_ = int(this.cells.length);
            _loc3_ = 0;
            while(_loc3_ < _loc2_)
            {
               this.cells[_loc3_].setFilters(param1);
               _loc3_++;
            }
            this.totalText.text = CN.replaceString(CN.SKILL_TOTAL_SKILL_TIP,param1);
         }
      }
      
      private function init() : void
      {
         this._renShuJingJie = BaseUtil.getLabel2(LangUtilUI.get("UI_57"),56);
         this._renShuJingJie.x = 80;
         this._renShuJingJie.y = 9;
         addChild(this._renShuJingJie);
         this.cells = [this.cell0,this.cell1,this.cell2,this.cell3,this.cell4,this.cell5,this.cell6];
         var _loc1_:int = int(this.cells.length);
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            this.cells[_loc2_].setData(CN.SKILL_STATES[_loc2_]);
            _loc2_++;
         }
         this.updateData(0);
         BaseUtil.setAsCommonFont(this.totalText);
      }
   }
}

