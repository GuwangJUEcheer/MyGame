package com.mxw.uifl.controls.mentoring
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.data.CharXieOnlineInfo;
   import com.mxw.data.CharacterFullInfo;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Sprite;
   import flash.text.TextFormatAlign;
   
   public class OnLineLastWeekTimePanel extends Sprite
   {
      
      private var _def:MLabel;
      
      private var _width:int = 230;
      
      private var _skill:MLabel;
      
      private var _line:Sprite;
      
      private var _xielunyan:MLabel;
      
      private var _avd:MLabel;
      
      private var _atk:MLabel;
      
      private var _onlineTime:MLabel;
      
      private var _bamen:MLabel;
      
      private var _bsk:MLabel;
      
      private var _chengjiu:MLabel;
      
      public function OnLineLastWeekTimePanel()
      {
         super();
         this.init();
         this.dolayout();
      }
      
      private function newMLabel(param1:String, param2:int, param3:int = 20, param4:uint = 16777215) : MLabel
      {
         var _loc5_:MLabel = BaseUtil.getLabel(param1,param4);
         _loc5_.adjustContent = false;
         _loc5_.align = TextFormatAlign.LEFT;
         _loc5_.width = param2;
         _loc5_.height = param3;
         addChild(_loc5_);
         return _loc5_;
      }
      
      private function init() : void
      {
         this._onlineTime = this.newMLabel(CN.replaceString(LangUtil.get("ONLINE_LASTWEEK_TIME"),0,0),this._width);
         this._atk = this.newMLabel(CN.ITEM_ATTR_NAME_ATK,(this._width - 10) / 2);
         this._def = this.newMLabel(CN.ITEM_ATTR_NAME_DEF,(this._width - 10) / 2);
         this._bsk = this.newMLabel(CN.ITEM_ATTR_NAME_BSK,(this._width - 10) / 2);
         this._avd = this.newMLabel(CN.ITEM_ATTR_NAME_AVD,(this._width - 10) / 2);
         this._skill = this.newMLabel(LangUtil.get("REN_SHU"),(this._width - 10) / 2);
         this._bamen = this.newMLabel(LangUtil.get("CHAR_TAB_BTN_2"),(this._width - 10) / 2);
         this._xielunyan = this.newMLabel(LangUtil.get("CHAR_TAB_BTN_5"),(this._width - 10) / 2);
         this._chengjiu = this.newMLabel(LangUtil.get("CHAR_TAB_BTN_4"),(this._width - 10) / 2);
         this._line = new LineHPicF();
         this._line.width = this._width;
         this._line.height = 2;
         addChild(this._line);
      }
      
      public function setPiont(param1:CharacterFullInfo, param2:CharXieOnlineInfo) : void
      {
         var _loc3_:String = Math.floor(param2.online / 60) + "";
         _loc3_ = _loc3_.length < 2 ? "0" + _loc3_ : _loc3_;
         var _loc4_:String = param2.online - Math.floor(param2.online / 60) * 60 + "";
         _loc4_ = _loc4_.length < 2 ? "0" + _loc4_ : _loc4_;
         this._onlineTime.text = CN.replaceString(LangUtil.get("ONLINE_LASTWEEK_TIME"),_loc3_,_loc4_);
         this._atk.text = CN.ITEM_ATTR_NAME_ATK + "  " + param1.atk;
         this._def.text = CN.ITEM_ATTR_NAME_DEF + "  " + param1.def;
         this._bsk.text = CN.ITEM_ATTR_NAME_BSK + "  " + param1.bsk;
         this._avd.text = CN.ITEM_ATTR_NAME_AVD + "  " + param1.avd;
         this._skill.text = LangUtil.get("REN_SHU") + "  " + param1.skillLevel;
         this._bamen.text = LangUtil.get("CHAR_TAB_BTN_2") + "  " + param1.jingmaiLevel;
         this._xielunyan.text = LangUtil.get("CHAR_TAB_BTN_5") + "  " + param2.xie_level;
         this._chengjiu.text = LangUtil.get("CHAR_TAB_BTN_4") + "  " + param1.chengjiuPoints;
      }
      
      private function dolayout() : void
      {
         this._onlineTime.x = 0;
         this._onlineTime.y = 0;
         this._line.x = 0;
         this._line.y = this._onlineTime.y + this._onlineTime.height + 2;
         this._atk.x = 5;
         this._atk.y = this._line.y + this._line.height + 2;
         this._def.x = 5;
         this._def.y = this._atk.y + this._atk.height + 2;
         this._bsk.x = 5;
         this._bsk.y = this._def.y + this._def.height + 2;
         this._avd.x = 5;
         this._avd.y = this._bsk.y + this._bsk.height + 2;
         this._skill.x = this._atk.x + this._atk.width + 5;
         this._skill.y = this._atk.y;
         this._bamen.x = this._skill.x;
         this._bamen.y = this._def.y;
         this._xielunyan.x = this._skill.x;
         this._xielunyan.y = this._bsk.y;
         this._chengjiu.x = this._skill.x;
         this._chengjiu.y = this._avd.y;
      }
   }
}

