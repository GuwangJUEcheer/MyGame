package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.KeyDef;
   import com.mxw.common.tools.PicTool;
   import com.mxw.data.skill.SkillInfo;
   import com.mxw.uifl.base.controls.MCell;
   import com.mxw.uifl.base.controls.tips.MToolTipSkill;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.utils.KeyUtil;
   import flash.display.MovieClip;
   
   public class KeyboardListCell extends MCell
   {
      
      private var tipData:Object;
      
      private var _icon:*;
      
      public function KeyboardListCell()
      {
         super();
      }
      
      public function getIconCopy() : MovieClip
      {
         if(this._icon)
         {
            return BaseUtil.getMCCopy(this._icon);
         }
         return null;
      }
      
      override public function setCellValue(param1:*) : void
      {
         var _loc2_:SkillInfo = null;
         this.removeData();
         if(param1 != null)
         {
            value = param1;
            if(param1.type != KeyDef.KEY_TYPE_SKILL)
            {
               this._icon = new KeyboardShortcurIconF();
               this._icon.text = KeyUtil.getShortcutKeyName(value.id);
               this._icon.x = (width - this._icon.width) / 2;
               this._icon.y = (height - this._icon.height) / 2;
            }
            else
            {
               this._icon = PicTool.getSkillPic(param1.id);
               this._icon.x = this._icon.y = 3;
               _loc2_ = API.dataCenter.getSkillInfo(param1.id);
               if(Boolean(_loc2_) && Boolean(API) && Boolean(API.dataCenter) && Boolean(API.dataCenter.stats))
               {
                  this.tipData = API.dataCenter.createSkillObject(_loc2_);
                  itemTooltip = MToolTipSkill.createToolTip(PopUpMananger.stage,this._icon,this.tipData,MToolTipSkill.SKILL_TYPE_PLAYER);
               }
            }
            addChild(this._icon);
         }
      }
      
      override public function removeData() : void
      {
         if(this._icon != null)
         {
            removeChild(this._icon);
         }
         value = this._icon = this.tipData = null;
         if(itemTooltip)
         {
            itemTooltip.removeTip();
            itemTooltip = null;
         }
      }
   }
}

