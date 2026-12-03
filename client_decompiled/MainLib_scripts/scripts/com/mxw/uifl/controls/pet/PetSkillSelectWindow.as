package com.mxw.uifl.controls.pet
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.events.UIMainEvent;
   import fl.controls.List;
   import fl.data.DataProvider;
   
   public class PetSkillSelectWindow extends UIWindow
   {
      
      private var _list:List;
      
      public function PetSkillSelectWindow()
      {
         super(444,423,false);
         title = CN.PETSKILLSELECTWINDOW_TITLE;
      }
      
      override public function initWindow() : void
      {
         this._list = new List();
         this._list.x = _contentBg.x + 4;
         this._list.y = _contentBg.y + 4;
         this._list.width = _contentBg.width - 10;
         this._list.height = _contentBg.height - 12;
         this._list.setStyle("cellRenderer",PetSkillItemRenderer);
         this._list.rowHeight = 60;
         addChild(this._list);
         this._list.addEventListener(PetSkillItemRenderer.SELECTED_SKILL,this.selectedSkillHandler);
         this.setSkills();
      }
      
      override protected function drawSkin(param1:Boolean) : void
      {
         super.drawSkin(param1);
         _contentBg = new MYellow_background();
         _contentBg.width = _width - UIConfig.CONTENT_GAP * 2;
         _contentBg.y = 38;
         _contentBg.height = _height - _contentBg.y - UIConfig.CONTENT_GAP;
         _contentBg.x = UIConfig.CONTENT_GAP;
         addChild(_contentBg);
      }
      
      private function setSkills() : void
      {
         var _loc3_:String = null;
         var _loc1_:Object = ImgUtil.getImg(ImgType.Skill,"PetSkill");
         var _loc2_:Array = new Array();
         for(_loc3_ in _loc1_)
         {
            if(!PetManager.getInstance().isWeiShouSkill(int(_loc3_)))
            {
               _loc2_.push({"skillId":_loc3_});
            }
         }
         this._list.dataProvider = new DataProvider(_loc2_);
      }
      
      private function selectedSkillHandler(param1:UIMainEvent) : void
      {
         param1.stopImmediatePropagation();
         var _loc2_:PetSkillResetWindow = API.ui.content.windowMap[UIConfig.PetSkillResetWindow];
         if(_loc2_)
         {
            _loc2_.setResetSkill(param1.data.skillId);
         }
      }
   }
}

