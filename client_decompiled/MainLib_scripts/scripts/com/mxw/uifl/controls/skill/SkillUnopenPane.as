package com.mxw.uifl.controls.skill
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtilUI;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.text.TextField;
   
   public class SkillUnopenPane extends Sprite
   {
      
      public var tipText:TextField;
      
      private var _xueXiFangFa:DisplayObject;
      
      public function SkillUnopenPane()
      {
         super();
         this._xueXiFangFa = BaseUtil.getLabel2(LangUtilUI.get("UI_55"),56);
         this._xueXiFangFa.x = 77;
         addChild(this._xueXiFangFa);
         this.tipText.text = CN.SHANG_WEI_KE_ZHI;
      }
   }
}

