package com.mxw.uifl.controls.skill
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.ui.Style;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.text.TextField;
   
   public class SkillStatesPaneCell extends Sprite
   {
      
      private var reqFloorCount:int;
      
      public var titleText:TextField;
      
      private var icon:MovieClip;
      
      public var infoText:TextField;
      
      public var iconBg:Sprite;
      
      public function SkillStatesPaneCell()
      {
         super();
         this.iconBg.filters = Style.getDisableFilter();
         this.titleText.textColor = 9671571;
         this.titleText.text = this.infoText.text = "";
         BaseUtil.setAsCommonFont(this.titleText);
         BaseUtil.setAsCommonFont(this.infoText);
      }
      
      public function setFilters(param1:int) : void
      {
         this.iconBg.filters = param1 >= this.reqFloorCount ? null : Style.getDisableFilter();
         this.titleText.textColor = param1 >= this.reqFloorCount ? 13087055 : 9671571;
      }
      
      public function setData(param1:Object) : void
      {
         this.titleText.text = param1.title;
         this.infoText.text = CN.replaceString(CN.SKILL_STATES_REQ_FLOOR,param1.reqFloorCount);
         this.reqFloorCount = param1.reqFloorCount;
         this.icon = PicTool.getRenShuJingJieIcon(param1.id);
         if(this.icon)
         {
            this.icon.x = this.icon.y = 17;
            this.iconBg.addChild(this.icon);
         }
      }
   }
}

