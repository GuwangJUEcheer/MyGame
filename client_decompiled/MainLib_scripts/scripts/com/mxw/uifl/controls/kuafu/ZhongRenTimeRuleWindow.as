package com.mxw.uifl.controls.kuafu
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.controls.component.LeafBorder;
   
   public class ZhongRenTimeRuleWindow extends MWindow
   {
      
      private var siBeginDate:Date;
      
      private var baEndDate:Date;
      
      private var shiLiuEndDate:Date;
      
      private var gjEndDate:Date;
      
      private var fhEndDate:Date;
      
      private var sanErBeginDate:Date;
      
      private var siEndDate:Date;
      
      private var zhongRenInfo:ZhongRenExamInfo = ZhongRenExamInfo.getInstance();
      
      private var shiLiuBeginDate:Date;
      
      private var fhBeginDate:Date;
      
      private var xzEndDate:Date;
      
      private var bmEndDate:Date;
      
      private var xzBeginDate:Date;
      
      private var _contentBg:LeafBorder;
      
      private var _descField:TextArea2;
      
      private var bmBeginDate:Date;
      
      private var _timeField:TextArea2;
      
      private var zwEndDate:Date;
      
      private var gjBeginDate:Date;
      
      private var zwBeginDate:Date;
      
      private var sanErEndDate:Date;
      
      private var baBeginDate:Date;
      
      public function ZhongRenTimeRuleWindow()
      {
         super();
         this.createChildren();
      }
      
      override public function get width() : Number
      {
         return background.width;
      }
      
      private function setAllTime() : void
      {
         this.bmBeginDate = this.zhongRenInfo.getBeginDate(0);
         this.bmEndDate = this.zhongRenInfo.getEndDate(0);
         this.zwBeginDate = this.zhongRenInfo.getBeginDate(1);
         this.zwEndDate = this.zhongRenInfo.getEndDate(1);
         this.xzBeginDate = this.zhongRenInfo.getBeginDate(2);
         this.xzEndDate = this.zhongRenInfo.getEndDate(2);
         this.fhBeginDate = this.zhongRenInfo.getBeginDate(3);
         this.fhEndDate = this.zhongRenInfo.getEndDate(3);
         this.sanErBeginDate = this.zhongRenInfo.getBeginDate(4);
         this.sanErEndDate = this.zhongRenInfo.getEndDate(4);
         this.shiLiuBeginDate = this.zhongRenInfo.getBeginDate(5);
         this.shiLiuEndDate = this.zhongRenInfo.getEndDate(5);
         this.baBeginDate = this.zhongRenInfo.getBeginDate(6);
         this.baEndDate = this.zhongRenInfo.getEndDate(6);
         this.siBeginDate = this.zhongRenInfo.getBeginDate(7);
         this.siEndDate = this.zhongRenInfo.getEndDate(7);
         this.gjBeginDate = this.zhongRenInfo.getBeginDate(8);
         this.gjEndDate = this.zhongRenInfo.getEndDate(8);
      }
      
      private function createChildren() : void
      {
         background = new MessageTipPane2_background();
         background.width = 310;
         background.height = 422;
         addChild(background);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         this._contentBg = new LeafBorder(30);
         this._contentBg.setSize(background.width - UIConfig.CONTENT_GAP * 2,background.height - UIConfig.CONTENT_GAP - 32);
         this._contentBg.setPosition(UIConfig.CONTENT_GAP,32);
         this._contentBg.labelText = LangUtil.get("ZHONGREN_TIME_RULE_BUTTON_NAME");
         addChild(this._contentBg);
         this._timeField = new TextArea2();
         this._timeField.hasGlow = true;
         this._timeField.setSize(this._contentBg.width,75);
         this._timeField.setPosition(this._contentBg.x,this._contentBg.y + 5);
         addChild(this._timeField);
         this._descField = new TextArea2();
         this._descField.paddingV = 8;
         this._descField.setSkin(MPane_background);
         this._descField.hasGlow = true;
         this._descField.setSize(this._contentBg.width - UIConfig.BORDER_GAP * 2,this._contentBg.height - UIConfig.BORDER_GAP - 72);
         this._descField.setPosition(this._contentBg.x + UIConfig.BORDER_GAP,this._contentBg.y + 72);
         addChild(this._descField);
         this.initView();
         drawWindowLayout();
      }
      
      override public function get height() : Number
      {
         return background.height;
      }
      
      private function initView() : void
      {
         this.setAllTime();
         var _loc1_:String = CN.replaceString(LangUtil.get("ZHONGREN_TIMERULE_BAOMING"),this.zhongRenInfo.formatNum(this.bmBeginDate.month + 1),this.zhongRenInfo.formatNum(this.bmBeginDate.date),this.zhongRenInfo.formatNum(this.bmBeginDate.hours),this.zhongRenInfo.formatNum(this.bmBeginDate.minutes),this.zhongRenInfo.formatNum(this.bmEndDate.month + 1),this.zhongRenInfo.formatNum(this.bmEndDate.date),this.zhongRenInfo.formatNum(this.bmEndDate.hours),this.zhongRenInfo.formatNum(this.bmEndDate.minutes));
         var _loc2_:String = CN.replaceString(LangUtil.get("ZHONGREN_TIMERULE_ZHUWEI"),this.zhongRenInfo.formatNum(this.zwBeginDate.month + 1),this.zhongRenInfo.formatNum(this.zwBeginDate.date),this.zhongRenInfo.formatNum(this.zwBeginDate.hours),this.zhongRenInfo.formatNum(this.zwBeginDate.minutes),this.zhongRenInfo.formatNum(this.zwEndDate.month + 1),this.zhongRenInfo.formatNum(this.zwEndDate.date),this.zhongRenInfo.formatNum(this.zwEndDate.hours),this.zhongRenInfo.formatNum(this.zwEndDate.minutes));
         var _loc3_:String = _loc1_ + _loc2_;
         this._timeField.htmlText = _loc3_;
         var _loc4_:String = LangUtil.get("ZHONGREN_TIMERULE_DESC1");
         var _loc5_:String = CN.replaceString(LangUtil.get("ZHONGREN_TIMERULE_DESC2"),this.zhongRenInfo.formatNum(this.xzBeginDate.month + 1),this.zhongRenInfo.formatNum(this.xzBeginDate.date));
         var _loc6_:String = CN.replaceString(LangUtil.get("ZHONGREN_TIMERULE_DESC3"),this.zhongRenInfo.formatNum(this.xzBeginDate.hours),this.zhongRenInfo.formatNum(this.xzBeginDate.minutes),this.zhongRenInfo.formatNum(this.xzEndDate.hours),this.zhongRenInfo.formatNum(this.xzEndDate.minutes),this.zhongRenInfo.formatNum(this.fhBeginDate.hours),this.zhongRenInfo.formatNum(this.fhBeginDate.minutes),this.zhongRenInfo.formatNum(this.fhEndDate.hours),this.zhongRenInfo.formatNum(this.fhEndDate.minutes));
         var _loc7_:String = CN.replaceString(LangUtil.get("ZHONGREN_TIMERULE_DESC4"),this.zhongRenInfo.formatNum(this.sanErBeginDate.month + 1),this.zhongRenInfo.formatNum(this.sanErBeginDate.date));
         var _loc8_:String = CN.replaceString(LangUtil.get("ZHONGREN_TIMERULE_DESC5"),this.zhongRenInfo.formatNum(this.sanErBeginDate.hours),this.zhongRenInfo.formatNum(this.sanErBeginDate.minutes),this.zhongRenInfo.formatNum(this.sanErEndDate.hours),this.zhongRenInfo.formatNum(this.sanErEndDate.minutes));
         var _loc9_:String = CN.replaceString(LangUtil.get("ZHONGREN_TIMERULE_DESC6"),this.zhongRenInfo.formatNum(this.shiLiuBeginDate.hours),this.zhongRenInfo.formatNum(this.shiLiuBeginDate.minutes),this.zhongRenInfo.formatNum(this.shiLiuEndDate.hours),this.zhongRenInfo.formatNum(this.shiLiuEndDate.minutes));
         var _loc10_:String = CN.replaceString(LangUtil.get("ZHONGREN_TIMERULE_DESC7"),this.zhongRenInfo.formatNum(this.baBeginDate.hours),this.zhongRenInfo.formatNum(this.baBeginDate.minutes),this.zhongRenInfo.formatNum(this.baEndDate.hours),this.zhongRenInfo.formatNum(this.baEndDate.minutes));
         var _loc11_:String = CN.replaceString(LangUtil.get("ZHONGREN_TIMERULE_DESC8"),this.zhongRenInfo.formatNum(this.siBeginDate.hours),this.zhongRenInfo.formatNum(this.siBeginDate.minutes),this.zhongRenInfo.formatNum(this.siEndDate.hours),this.zhongRenInfo.formatNum(this.siEndDate.minutes));
         var _loc12_:String = CN.replaceString(LangUtil.get("ZHONGREN_TIMERULE_DESC9"),this.zhongRenInfo.formatNum(this.gjBeginDate.hours),this.zhongRenInfo.formatNum(this.gjBeginDate.minutes),this.zhongRenInfo.formatNum(this.gjEndDate.hours),this.zhongRenInfo.formatNum(this.gjEndDate.minutes));
         var _loc13_:String = _loc4_ + _loc5_ + _loc6_ + _loc7_ + _loc8_ + _loc9_ + _loc10_ + _loc11_ + _loc12_;
         this._descField.htmlText = _loc13_;
      }
   }
}

