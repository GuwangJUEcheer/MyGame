package com.mxw.uifl.controls.yiZhi
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MToolTip;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.utils.StyleUtil;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class TeacherCell extends Sprite
   {
      
      public var zhaoHuanBtn:MButton3;
      
      private var _position:int;
      
      private var _data:Object;
      
      private var _overSkin:Sprite;
      
      private var _light:Boolean;
      
      private var _zhanHuanTip:MToolTip;
      
      private var _header:MovieClip;
      
      private var _paoPao:MovieClip;
      
      public function TeacherCell(param1:Object, param2:int)
      {
         var _loc3_:String = null;
         super();
         this._position = param2;
         if(param1)
         {
            this._data = param1;
            this._header = new UISwfMovieClipAgent("UISwf_yizhi_npc" + (param2 + 1),true).mcIgnoreLoading;
            this._header.buttonMode = true;
            addChild(this._header);
            this._header.addEventListener(MouseEvent.CLICK,this.clickTeacherHandler);
            this._overSkin = new UISwfMovieClipAgent("UISwf_yizhi_YellowBorder",true).mcIgnoreLoading;
            this._overSkin.width = 57;
            this._overSkin.height = 57;
            this._overSkin.mouseEnabled = this._overSkin.mouseChildren = false;
            addChild(this._overSkin);
            this._overSkin.visible = false;
            if(this._data.special.needYuanBao > 0)
            {
               this.zhaoHuanBtn = BaseUtil.getButton(LangUtil.get("YIZHI_ZHAOHUAN_BUTTON_NAME"));
               this.zhaoHuanBtn.isScale9Grid = false;
               this.zhaoHuanBtn.width = UIConfig.btn_width_two;
               this.zhaoHuanBtn.x = (width - this.zhaoHuanBtn.width) / 2;
               this.zhaoHuanBtn.y = height - this.zhaoHuanBtn.height / 2;
               addChild(this.zhaoHuanBtn);
               this.zhaoHuanBtn.visible = false;
               this.zhaoHuanBtn.addEventListener(MouseEvent.CLICK,this.zhaoHuanHandler);
            }
            this._paoPao = new UISwfMovieClipAgent("UISwf_yizhi_PaoPao",true).mcIgnoreLoading;
            this._paoPao.x = width - 22;
            this._paoPao.y = -22;
            this._paoPao.visible = false;
            this._paoPao.mouseChildren = this._paoPao.mouseEnabled = false;
            addChild(this._paoPao);
            this.lightTeacher(false);
            _loc3_ = "<font color=\'#ffffff\'>" + StringTool.getNpcString(this._data.npcId) + "</font><br>" + "<font color=\'#fff000\'>" + CN.replaceString(LangUtil.get("YIZHI_STUDY_FEI_YONG"),this._data.needYueLi);
            MToolTipText.createToolTip(API.stage,this._header,_loc3_);
            this._header.addEventListener(MouseEvent.ROLL_OUT,this.outHandler);
            this._header.addEventListener(MouseEvent.ROLL_OVER,this.overHandler);
         }
      }
      
      private function sureToZhaoHuan(param1:Object) : void
      {
         if(param1 == null)
         {
            return;
         }
         YiZhiManager.getInstance().isPrompt = !param1;
         YiZhiManager.getInstance().zhaoHuanTeacher(this._position,this._data.special.needYuanBao);
      }
      
      private function overHandler(param1:MouseEvent) : void
      {
         this._overSkin.visible = true;
      }
      
      private function outHandler(param1:MouseEvent) : void
      {
         this._overSkin.visible = false;
      }
      
      public function setZhaoHunButtonVisible(param1:Boolean) : void
      {
         var _loc2_:String = null;
         this.removeZhaoHuanTip();
         if(this.zhaoHuanBtn)
         {
            this.zhaoHuanBtn.visible = param1;
            this._header.mouseChildren = this._header.mouseEnabled = this._header.useHandCursor = param1;
            if(param1)
            {
               _loc2_ = CN.replaceString(LangUtil.get("YIZHI_ZHAN_HUAN_NPC_TIP"),YiZhiManager.getInstance().zhaoHuanCnt,YiZhiManager.getInstance().zhaoHuanTotal,this._data.special.needYuanBao);
               this._zhanHuanTip = MToolTipText.createToolTip(API.stage,this,_loc2_);
            }
         }
      }
      
      private function removeZhaoHuanTip() : void
      {
         if(this._zhanHuanTip)
         {
            this._zhanHuanTip.removeTip();
            this._zhanHuanTip = null;
         }
      }
      
      public function get data() : Object
      {
         return this._data;
      }
      
      private function clickTeacherHandler(param1:MouseEvent) : void
      {
         if(Boolean(this.zhaoHuanBtn) && this.zhaoHuanBtn.visible)
         {
            this.zhaoHuanHandler(null);
         }
         else
         {
            YiZhiManager.getInstance().requestYiZhi(this._position,this._data.needYueLi);
            this._paoPao.visible = false;
         }
      }
      
      private function zhaoHuanHandler(param1:MouseEvent) : void
      {
         var _loc2_:String = null;
         if(YiZhiManager.getInstance().zhaoHuanCnt >= YiZhiManager.getInstance().zhaoHuanTotal)
         {
            API.ui.addNotice(LangUtil.get("YIZHI_NPC_ZHAOHUAN_FINISHED"));
            return;
         }
         if(YiZhiManager.getInstance().isPrompt)
         {
            _loc2_ = CN.replaceString(LangUtil.get("YIZHI_ZHAO_HUAN_NPC_DILOG_TEXT"),this._data.special.needYuanBao,StringTool.getNpcString(this._data.npcId));
            MDialog.showCheckBoxDialog(_loc2_,true,this.sureToZhaoHuan,LangUtil.get("YIZHI_ZHAO_HUAN_NPC_DILOG_CHECK_TEXT"));
         }
         else
         {
            this.sureToZhaoHuan(true);
         }
      }
      
      public function destroy() : void
      {
         this._header.removeEventListener(MouseEvent.CLICK,this.clickTeacherHandler);
         this._header.removeEventListener(MouseEvent.ROLL_OUT,this.outHandler);
         this._header.removeEventListener(MouseEvent.ROLL_OVER,this.overHandler);
         if(this.zhaoHuanBtn)
         {
            this.zhaoHuanBtn.removeEventListener(MouseEvent.CLICK,this.zhaoHuanHandler);
         }
         BaseUtil.removeAllChild(this);
      }
      
      public function lightTeacher(param1:Boolean) : void
      {
         this._light = param1;
         if(param1)
         {
            this._header.mouseChildren = this._header.mouseEnabled = this._header.useHandCursor = true;
            if(this.zhaoHuanBtn)
            {
               this.zhaoHuanBtn.visible = false;
               this.removeZhaoHuanTip();
            }
         }
         else if(this.zhaoHuanBtn)
         {
            this._header.mouseChildren = this._header.mouseEnabled = this._header.useHandCursor = this.zhaoHuanBtn.visible;
         }
         else
         {
            this._header.mouseChildren = this._header.mouseEnabled = this._header.useHandCursor = false;
         }
         if(param1)
         {
            this._header.filters = null;
         }
         else
         {
            this._header.filters = [StyleUtil.getGrayFilter()];
         }
      }
      
      public function showPaoPao(param1:Boolean) : void
      {
         this._paoPao.visible = param1;
      }
   }
}

