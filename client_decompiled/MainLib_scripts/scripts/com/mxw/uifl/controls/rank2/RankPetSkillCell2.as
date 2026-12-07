package com.mxw.uifl.controls.rank2
{
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.tools.PicTool;
   import com.mxw.uifl.base.controls.MCell;
   import com.mxw.uifl.base.controls.tips.MToolTipSkill;
   import flash.display.Sprite;
   
   public class RankPetSkillCell2 extends MCell
   {
      
      private var cellBg:Sprite;
      
      public function RankPetSkillCell2()
      {
         super();
         this.initUI();
      }
      
      override public function removeData() : void
      {
         if(icon)
         {
            removeChild(icon);
         }
         icon = null;
         if(itemTooltip != null)
         {
            itemTooltip.removeTip();
            itemTooltip = null;
         }
      }
      
      private function initUI() : void
      {
         this.cellBg = new UISwfMovieClipAgent("UISwf_RankWindow_EquipCell",true).mcIgnoreLoading;
         addChild(this.cellBg);
      }
      
      override public function setCellValue(param1:*) : void
      {
         this.removeData();
         if(param1)
         {
            buttonMode = true;
            value = param1;
            icon = PicTool.getPetSkillPic(param1.id);
            icon.x = icon.y = 3;
            addChild(icon);
            itemTooltip = MToolTipSkill.createToolTip(stage,this,param1,MToolTipSkill.SKILL_TYPE_PET);
         }
      }
   }
}

