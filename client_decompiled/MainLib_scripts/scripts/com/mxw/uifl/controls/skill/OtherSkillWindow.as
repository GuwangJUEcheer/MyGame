package com.mxw.uifl.controls.skill
{
   import com.mxw.common.API;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.uifl.controls.spousal.WeddingWindowController;
   
   public class OtherSkillWindow extends SkillWindowF
   {
      
      public function OtherSkillWindow()
      {
         super();
         isMyself(false);
         title = LangUtil.get("OTHERSKILLWINDOW_TITLE");
      }
      
      override public function initWindow() : void
      {
         var _loc1_:Object = null;
         removeChild(stateBtn);
         if(!detailPane)
         {
            detailPane = new SkillDetailPaneF();
            detailPane.x = 242;
            detailPane.y = 65;
            detailPane.isMyself(_isMyself);
            addChild(detailPane);
         }
         if(API.dataCenter.isDataForSkillReady())
         {
            API.dataCenter.addCoupleSkillsToSkillInfoList(API.dataCenter.otherSkillInfoList);
            _loc1_ = API.dataCenter.getDataForSkill(API.dataCenter.otherSkillInfoList,WeddingWindowController.getInstance().Data.job);
            setData(_loc1_);
            initData();
         }
      }
   }
}

