package com.mxw.uifl.controls.troop
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.JobTool;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.Style;
   import com.mxw.roles.avatar.PortraitHead;
   import com.mxw.uifl.base.controls.MBar;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Sprite;
   import flash.text.TextField;
   
   public class TroopHPPaneCell extends Sprite
   {
      
      public var portraitBg:Sprite;
      
      protected var _data:Object;
      
      public var levelText:TextField;
      
      public var nameText:MLabel;
      
      private var _icon:PortraitHead;
      
      private var toolTip:MToolTipText;
      
      public var hpBar:MBar;
      
      private var starIcon:Sprite;
      
      public var mpBar:MBar;
      
      public function TroopHPPaneCell()
      {
         super();
         this.nameText = new MGlowLabel();
         this.nameText.adjustContent = false;
         this.nameText.width = 110;
         this.nameText.color = 16777215;
         this.nameText.setPosition(45,-2);
         addChild(this.nameText);
         this.portraitBg.mouseEnabled = this.portraitBg.mouseChildren = this.nameText.mouseEnabled = this.nameText.textField.mouseWheelEnabled = this.levelText.mouseEnabled = this.levelText.mouseWheelEnabled = this.hpBar.mouseEnabled = this.hpBar.mouseChildren = this.mpBar.mouseEnabled = this.mpBar.mouseChildren = false;
         buttonMode = true;
         this.nameText.y += 1;
         this.levelText.filters = BaseUtil.getGlowFilter();
      }
      
      private function removeData() : void
      {
         this.nameText.text = this.levelText.text = "";
         this.hpBar.setData(0,0);
         this.mpBar.setData(0,0);
         if(this._icon)
         {
            this.portraitBg.removeChild(this._icon);
            this._icon = null;
         }
         this._data = null;
         if(this.toolTip)
         {
            this.toolTip.removeTip();
            this.toolTip = null;
         }
      }
      
      public function removeStarIcon() : void
      {
         this._data.isCaptain = false;
         if(this.starIcon)
         {
            removeChild(this.starIcon);
            this.starIcon = null;
         }
      }
      
      public function updateMap(param1:int) : void
      {
         this._data.mapId = param1;
         this.setToolTip();
      }
      
      public function set data(param1:Object) : void
      {
         this.removeData();
         if(param1.face > 0)
         {
            this._icon = new PortraitHead(true,this.portraitBg.width - 5,this.portraitBg.height - 5,PortraitHead.TYPE_CHAR);
            this._icon.skin = param1.face;
            if(this._icon)
            {
               this._icon.x = this.portraitBg.width - this._icon.width >> 1;
               this._icon.y = this.portraitBg.height - this._icon.height >> 1;
               this.portraitBg.addChild(this._icon);
            }
         }
         this._data = param1;
         this.nameText.text = param1.name;
         this.levelText.text = param1.level;
         this.hpBar.setData(param1.hp,param1.maxHp);
         this.mpBar.setData(param1.mp,param1.maxMp);
         if(param1.isCaptain)
         {
            this.addStarIcon();
         }
         else if(this.starIcon)
         {
            this.removeStarIcon();
         }
         this.portraitBg.filters = !param1.isInSameMap || !param1.isOnline ? Style.getDisableFilter() : null;
         this.setToolTip();
      }
      
      public function updateStatus(param1:Boolean) : void
      {
         this._data.isInSameMap = param1;
         this.portraitBg.filters = !param1 || !this._data.isOnline ? Style.getDisableFilter() : null;
      }
      
      private function setToolTip() : void
      {
         var _loc1_:String = CN.replaceString(CN.TROOP_HP_BAR_TIP,this._data.name,this._data.level,JobTool.getJobString(this._data.jobId),this._data.family,this._data.hp,this._data.maxHp,this._data.mp,this._data.maxMp,StringTool.getMapString(this._data.mapId));
         if(this.toolTip)
         {
            this.toolTip.text = _loc1_;
         }
         else
         {
            this.toolTip = MToolTipText.createToolTip(stage,this,_loc1_);
         }
      }
      
      public function get data() : Object
      {
         return this._data;
      }
      
      public function addStarIcon() : void
      {
         this._data.isCaptain = true;
         this.starIcon = BaseUtil.getImageText(CN.TROOPCAPTAIN_ICON) as Sprite;
         this.starIcon.mouseChildren = this.starIcon.mouseEnabled = false;
         this.starIcon.x = this.hpBar.x + this.hpBar.barBg.width + 1;
         this.starIcon.y = this.hpBar.y + (this.hpBar.height + this.mpBar.height - 17 >> 1);
         addChild(this.starIcon);
      }
      
      public function updateHp(param1:int, param2:int, param3:int, param4:int) : void
      {
         this._data.hp = param1;
         this._data.maxHp = param2;
         this._data.mp = param3;
         this._data.maxMp = param4;
         this.hpBar.setData(param1,param2);
         this.mpBar.setData(param3,param4);
         this.setToolTip();
      }
      
      public function updateLevel(param1:int) : void
      {
         this._data.level = param1;
         this.levelText.text = "" + param1;
         this.setToolTip();
      }
   }
}

