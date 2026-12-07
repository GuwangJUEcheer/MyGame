package com.mxw.uifl.controls.kuafu
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.war.WarWorldcupResultInfo;
   import com.mxw.uifl.base.controls.FormItem2;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MTextInput2;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.controls.ProgramButton;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import com.mxw.uifl.controls.familly.ProgressView;
   import flash.display.DisplayObject;
   import flash.display.Graphics;
   import flash.display.Shape;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   
   public class ZhongRenResultWindow extends MWindow
   {
      
      private var _result:Array;
      
      private var _leftLabels:Array;
      
      private var _guanJunPrizeLabel:MLabel;
      
      private var _yaJunItem:FormItem2;
      
      private var _rightLinePanel:Shape;
      
      private var _rightLabel:Array;
      
      private var _guanJunItem:FormItem2;
      
      private var _timeViews:Array = [];
      
      private var _guanJunId:int;
      
      private var zhongRenInfo:ZhongRenExamInfo = ZhongRenExamInfo.getInstance();
      
      private var _finishRound:int;
      
      private var _leftLinePanel:Shape;
      
      private var _time:int;
      
      private var _guanJunBtn:ProgramButton;
      
      private var _currentState:int = 0;
      
      private var _yaJunPrizeLabel:MLabel;
      
      public function ZhongRenResultWindow()
      {
         super();
         this.init();
      }
      
      private function init() : void
      {
         var _loc1_:UISwfMovieClipAgent = null;
         startDragY = 55;
         _loc1_ = new UISwfMovieClipAgent("UISwf_ZhongRen_Background",true);
         background = _loc1_.mcIgnoreLoading;
         addChild(background);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         if(_loc1_.content)
         {
            this.createChildren();
         }
         else
         {
            graphics.clear();
            graphics.beginFill(0,0);
            graphics.drawRect(0,0,954,571);
            graphics.endFill();
            background.addEventListener(Event.COMPLETE,this.createChildren);
            ProgressView.showProgress(this,0);
         }
      }
      
      public function onWarWorldCup_updateCupResults(param1:Array, param2:int = -1) : void
      {
         var _loc5_:WarWorldcupResultInfo = null;
         var _loc6_:WarWorldcupResultInfo = null;
         this._result = param1;
         this._finishRound = param2;
         if(!this._leftLinePanel)
         {
            return;
         }
         if(!this._result && this._result.length != 32)
         {
            return;
         }
         var _loc3_:int = 0;
         while(_loc3_ < 16)
         {
            _loc5_ = this._result[_loc3_];
            _loc6_ = this._result[16 + _loc3_];
            MTextInput2(this._leftLabels[_loc3_]).text = _loc5_.name;
            MTextInput2(this._rightLabel[_loc3_]).text = _loc6_.name;
            if(_loc5_.rank > param2)
            {
               MTextInput2(this._leftLabels[_loc3_]).color = UIConfig.UI_GREEN;
            }
            else
            {
               MTextInput2(this._leftLabels[_loc3_]).color = UIConfig.UI_HUI_SE;
            }
            if(_loc6_.rank > param2)
            {
               MTextInput2(this._rightLabel[_loc3_]).color = UIConfig.UI_GREEN;
            }
            else
            {
               MTextInput2(this._rightLabel[_loc3_]).color = UIConfig.UI_HUI_SE;
            }
            if(this._currentState < _loc5_.rank)
            {
               this._currentState = _loc5_.rank;
            }
            if(this._currentState < _loc6_.rank)
            {
               this._currentState = _loc6_.rank;
            }
            _loc3_++;
         }
         this.updateTimeView();
         this.drawLines();
         var _loc4_:Array = [].concat(this._result);
         _loc4_.sortOn("rank",Array.NUMERIC | Array.DESCENDING);
         if(_loc4_[0].rank == KuaFuManager.RANK_GUANJUN)
         {
            this._guanJunItem.contentText = _loc4_[0].name;
            this._guanJunBtn.text = _loc4_[0].name;
            this._guanJunId = _loc4_[0].charId;
         }
         else
         {
            this._guanJunItem.contentText = LangUtil.get("FAMILLY_MANAGER_WU");
         }
         if(_loc4_[1].rank == KuaFuManager.RANK_2QIANG && _loc4_[1].rank != _loc4_[0].rank)
         {
            this._yaJunItem.contentText = _loc4_[1].name;
         }
         else
         {
            this._yaJunItem.contentText = LangUtil.get("FAMILLY_MANAGER_WU");
         }
      }
      
      private function initView() : void
      {
         var _loc3_:Array = null;
         var _loc4_:Array = null;
         var _loc5_:DisplayObject = null;
         var _loc6_:TextArea2 = null;
         var _loc1_:Object = ImgUtil.getImg(ImgType.WarWorldcup,"prize");
         if(_loc1_)
         {
            _loc1_ = ObjectAccessor.getFromObject(_loc1_,["winnerPrize"]);
            _loc3_ = String(_loc1_["5"]["quantitys"]).split(",");
            _loc4_ = String(_loc1_["4"]["quantitys"]).split(",");
            this._guanJunPrizeLabel.text = _loc3_[0] * 1000 + "";
            this._yaJunPrizeLabel.text = _loc4_[0] * 1000 + "";
         }
         var _loc2_:int = 0;
         while(_loc2_ < 5)
         {
            _loc5_ = new UISwfMovieClipAgent("UISwf_ZhongRenUI_TimePanelSKin",true).mcIgnoreLoading;
            _loc5_.x = 291 + _loc2_ * 75;
            _loc5_.y = 470;
            addChild(_loc5_);
            _loc6_ = new TextArea2(UIConfig.UI_YELLOW);
            _loc6_.paddingH = 0;
            _loc6_.hasGlow = true;
            _loc6_.algin = "center";
            _loc6_.setSize(78,44);
            _loc6_.setPosition(_loc5_.x - 2,_loc5_.y);
            addChild(_loc6_);
            this._timeViews.push(_loc6_);
            _loc2_++;
         }
         this.updateTimeView();
      }
      
      private function createChildren(param1:Event = null) : void
      {
         var _loc4_:DisplayObject = null;
         var _loc5_:DisplayObject = null;
         var _loc8_:DisplayObject = null;
         var _loc9_:DisplayObject = null;
         var _loc10_:Array = null;
         if(param1)
         {
            ProgressView.hideProgress(this);
         }
         graphics.clear();
         var _loc2_:DisplayObject = new UISwfMovieClipAgent("UISwf_ZhongRenUI_TextSKin",true).mcIgnoreLoading;
         _loc2_.x = 302;
         _loc2_.y = 53;
         addChild(_loc2_);
         var _loc3_:DisplayObject = new UISwfMovieClipAgent("UISwf_ZhongRenUI_HuoSKin",true).mcIgnoreLoading;
         _loc3_.x = 353;
         _loc3_.y = 166;
         addChild(_loc3_);
         _loc4_ = new UISwfMovieClipAgent("UISwf_ZhongRenUI_NamePanelSKin",true).mcIgnoreLoading;
         _loc4_.x = 77;
         _loc4_.y = 53;
         addChild(_loc4_);
         this._leftLinePanel = new Shape();
         this._leftLinePanel.x = 194;
         this._leftLinePanel.y = 67;
         addChild(this._leftLinePanel);
         this._leftLinePanel.filters = BaseUtil.getGlowFilter();
         _loc5_ = new UISwfMovieClipAgent("UISwf_ZhongRenUI_NamePanelSKin",true).mcIgnoreLoading;
         _loc5_.x = width - 199;
         _loc5_.y = _loc4_.y;
         addChild(_loc5_);
         this._rightLinePanel = new Shape();
         this._rightLinePanel.x = width - 194;
         this._rightLinePanel.y = this._leftLinePanel.y;
         addChild(this._rightLinePanel);
         this._rightLinePanel.filters = BaseUtil.getGlowFilter();
         this._guanJunBtn = new ProgramButton();
         this._guanJunBtn.width = 186;
         this._guanJunBtn.height = 60;
         this._guanJunBtn.style = {"upSkin":"UISwf_ZhongRenUI_ButtonUpSkin"};
         this._guanJunBtn.tf.y = 20;
         this._guanJunBtn.x = 387;
         this._guanJunBtn.y = 250;
         this._guanJunBtn.addEventListener(MouseEvent.CLICK,this.onClickGuanJunBtn);
         addChild(this._guanJunBtn);
         this._guanJunItem = BaseUtil.getFormItem(LangUtil.get("ZHONGREN_GUANJUN"),[UIConfig.UI_RED,UIConfig.UI_YELLOW],[40,90],false);
         this._guanJunItem.contentLabel.bold = true;
         this._guanJunItem.titleLabel.bold = true;
         this._guanJunItem.setPosition(373,372);
         addChild(this._guanJunItem);
         var _loc6_:Object = ImgUtil.getImg(ImgType.WarWorldcup,"prize");
         if(_loc6_)
         {
            _loc6_ = ObjectAccessor.getFromObject(_loc6_,["championPrize"]);
            _loc10_ = String(_loc6_).split(",");
         }
         var _loc7_:SimpleItemCell = new SimpleItemCell();
         _loc7_.itemData = ItemFactory.createSingleItem(int(_loc10_[0]));
         _loc7_.x = this._guanJunItem.x + this._guanJunItem.width + 15;
         _loc7_.y = 352;
         addChild(_loc7_);
         this._yaJunItem = BaseUtil.getFormItem(LangUtil.get("ZHONGREN_YAJUN"),[UIConfig.UI_RED,UIConfig.UI_YELLOW],[40,90],false);
         this._yaJunItem.contentLabel.bold = true;
         this._yaJunItem.titleLabel.bold = true;
         this._yaJunItem.setPosition(this._guanJunItem.x,352 + 57);
         addChild(this._yaJunItem);
         this._guanJunPrizeLabel = BaseUtil.getLabel("",UIConfig.UI_YELLOW);
         this._guanJunPrizeLabel.adjustContent = false;
         this._guanJunPrizeLabel.align = "right";
         this._guanJunPrizeLabel.width = 40;
         this._guanJunPrizeLabel.setPosition(this._guanJunItem.x + this._guanJunItem.width + 10,_loc7_.y + _loc7_.height);
         addChild(this._guanJunPrizeLabel);
         _loc8_ = BaseUtil.getImageText(CN.QUAN_ICON);
         _loc8_.x = this._guanJunPrizeLabel.x + this._guanJunPrizeLabel.width + 4;
         _loc8_.y = this._guanJunPrizeLabel.y + 3;
         addChild(_loc8_);
         this._yaJunPrizeLabel = BaseUtil.getLabel("",UIConfig.UI_YELLOW);
         this._yaJunPrizeLabel.adjustContent = false;
         this._yaJunPrizeLabel.align = "right";
         this._yaJunPrizeLabel.width = 40;
         this._yaJunPrizeLabel.setPosition(this._guanJunPrizeLabel.x,this._yaJunItem.y);
         addChild(this._yaJunPrizeLabel);
         _loc9_ = BaseUtil.getImageText(CN.QUAN_ICON);
         _loc9_.x = _loc8_.x;
         _loc9_.y = this._yaJunPrizeLabel.y + 3;
         addChild(_loc9_);
         this.createLabels();
         this.initView();
         if(this._result)
         {
            this.onWarWorldCup_updateCupResults(this._result,this._finishRound);
         }
         this.drawWindowLayout();
      }
      
      private function onClickGuanJunBtn(param1:MouseEvent) : void
      {
         if(this._guanJunBtn.text)
         {
            if(this._guanJunBtn.text.length < 1)
            {
               this._guanJunId = -1;
            }
         }
         else
         {
            this._guanJunId = -1;
         }
         if(this._guanJunId > 0)
         {
            API.client.requestWarWorldcup_getWinnerInfo(this._guanJunId);
            this._time = setTimeout(this.openOtherChar,300);
         }
      }
      
      private function drawLine(param1:Point, param2:Point, param3:int, param4:int, param5:int, param6:Graphics) : void
      {
         var _loc13_:int = 0;
         var _loc14_:int = 0;
         if(!this._result || this._result.length == 0)
         {
            return;
         }
         var _loc7_:int = param3;
         var _loc8_:int = _loc7_ + param4;
         _loc8_ = _loc8_ > this._result.length ? int(this._result.length) : _loc8_;
         var _loc9_:int = KuaFuManager.RANK_32QIANG;
         var _loc10_:int = _loc7_;
         while(_loc10_ < _loc8_)
         {
            if(_loc9_ < this._result[_loc10_].rank)
            {
               _loc9_ = int(this._result[_loc10_].rank);
            }
            _loc10_++;
         }
         var _loc11_:Boolean = param5 > this._currentState;
         var _loc12_:uint = 16777215;
         if(_loc9_ == KuaFuManager.RANK_GUANJUN)
         {
            _loc12_ = UIConfig.UI_ORANGE;
         }
         else if(_loc9_ < param5)
         {
            _loc12_ = UIConfig.UI_HUI_SE;
         }
         else if(_loc9_ > this._finishRound)
         {
            _loc12_ = UIConfig.UI_GREEN;
         }
         else
         {
            _loc12_ = 16777215;
         }
         param6.lineStyle(1,_loc12_);
         param6.moveTo(param1.x,param1.y);
         if(_loc11_)
         {
            _loc13_ = (param2.x - param1.x) / 2;
            _loc14_ = 2;
            if(_loc13_ < 0)
            {
               _loc14_ = -2;
               _loc13_ = -_loc13_;
            }
            _loc10_ = 0;
            while(_loc10_ < _loc13_)
            {
               param1.x += _loc14_;
               if(_loc10_ % 2 == 0)
               {
                  param6.lineTo(param1.x,param1.y);
               }
               else
               {
                  param6.moveTo(param1.x,param1.y);
               }
               _loc10_++;
            }
            _loc13_ = (param2.y - param1.y) / 2;
            _loc14_ = 2;
            if(_loc13_ < 0)
            {
               _loc14_ = -2;
               _loc13_ = -_loc13_;
            }
            _loc10_ = 0;
            while(_loc10_ < _loc13_)
            {
               param1.y += _loc14_;
               if(_loc10_ % 2 == 0)
               {
                  param6.lineTo(param2.x,param1.y);
               }
               else
               {
                  param6.moveTo(param2.x,param1.y);
               }
               _loc10_++;
            }
         }
         else
         {
            param6.lineTo(param2.x,param1.y);
            param6.lineTo(param2.x,param2.y);
         }
      }
      
      private function drawLines() : void
      {
         var _loc6_:Point = null;
         var _loc7_:Point = null;
         var _loc8_:Point = null;
         var _loc9_:Point = null;
         if(!this._leftLinePanel)
         {
            return;
         }
         this._leftLinePanel.graphics.clear();
         this._rightLinePanel.graphics.clear();
         var _loc1_:int = 41;
         var _loc2_:int = 28;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         while(_loc5_ < 16)
         {
            _loc6_ = new Point(_loc3_,_loc4_);
            _loc7_ = new Point(_loc3_ + _loc1_,_loc5_ % 2 == 0 ? _loc4_ + _loc2_ / 2 : _loc4_ - _loc2_ / 2);
            _loc8_ = new Point(-_loc3_,_loc4_);
            _loc9_ = new Point(-_loc3_ - _loc1_,_loc5_ % 2 == 0 ? _loc4_ + _loc2_ / 2 : _loc4_ - _loc2_ / 2);
            this.drawLine(_loc6_,_loc7_,_loc5_,1,KuaFuManager.RANK_16QIANG,this._leftLinePanel.graphics);
            this.drawLine(_loc8_,_loc9_,16 + _loc5_,1,KuaFuManager.RANK_16QIANG,this._rightLinePanel.graphics);
            _loc4_ += _loc2_ + 1;
            _loc5_++;
         }
         _loc4_ = _loc2_ / 2;
         _loc2_ = _loc2_ * 2 + 1;
         _loc3_ += _loc1_;
         _loc5_ = 0;
         while(_loc5_ < 8)
         {
            _loc6_ = new Point(_loc3_,_loc4_);
            _loc7_ = new Point(_loc3_ + _loc1_,_loc5_ % 2 == 0 ? _loc4_ + _loc2_ / 2 : _loc4_ - _loc2_ / 2);
            _loc8_ = new Point(-_loc3_,_loc4_);
            _loc9_ = new Point(-_loc3_ - _loc1_,_loc5_ % 2 == 0 ? _loc4_ + _loc2_ / 2 : _loc4_ - _loc2_ / 2);
            this.drawLine(_loc6_,_loc7_,_loc5_ * 2,2,KuaFuManager.RANK_8QIANG,this._leftLinePanel.graphics);
            this.drawLine(_loc8_,_loc9_,16 + _loc5_ * 2,2,KuaFuManager.RANK_8QIANG,this._rightLinePanel.graphics);
            _loc4_ += _loc2_ + 1;
            _loc5_++;
         }
         _loc4_ = _loc2_ / 2 + 14;
         _loc2_ = _loc2_ * 2 + 1;
         _loc3_ += _loc1_;
         _loc5_ = 0;
         while(_loc5_ < 4)
         {
            _loc6_ = new Point(_loc3_,_loc4_);
            _loc7_ = new Point(_loc3_ + _loc1_,_loc5_ % 2 == 0 ? _loc4_ + _loc2_ / 2 : _loc4_ - _loc2_ / 2);
            _loc8_ = new Point(-_loc3_,_loc4_);
            _loc9_ = new Point(-_loc3_ - _loc1_,_loc5_ % 2 == 0 ? _loc4_ + _loc2_ / 2 : _loc4_ - _loc2_ / 2);
            this.drawLine(_loc6_,_loc7_,_loc5_ * 4,4,KuaFuManager.RANK_4QIANG,this._leftLinePanel.graphics);
            this.drawLine(_loc8_,_loc9_,16 + _loc5_ * 4,4,KuaFuManager.RANK_4QIANG,this._rightLinePanel.graphics);
            _loc4_ += _loc2_ + 1;
            _loc5_++;
         }
         _loc4_ = _loc2_ / 2 + 14 + 28;
         _loc2_ = _loc2_ * 2 + 1;
         _loc3_ += _loc1_;
         _loc5_ = 0;
         while(_loc5_ < 2)
         {
            _loc6_ = new Point(_loc3_,_loc4_);
            _loc7_ = new Point(_loc3_ + _loc1_,_loc5_ % 2 == 0 ? _loc4_ + _loc2_ / 2 : _loc4_ - _loc2_ / 2);
            _loc8_ = new Point(-_loc3_,_loc4_);
            _loc9_ = new Point(-_loc3_ - _loc1_,_loc5_ % 2 == 0 ? _loc4_ + _loc2_ / 2 : _loc4_ - _loc2_ / 2);
            this.drawLine(_loc6_,_loc7_,_loc5_ * 8,8,KuaFuManager.RANK_2QIANG,this._leftLinePanel.graphics);
            this.drawLine(_loc8_,_loc9_,16 + _loc5_ * 8,8,KuaFuManager.RANK_2QIANG,this._rightLinePanel.graphics);
            _loc4_ += _loc2_ + 1;
            _loc5_++;
         }
         _loc4_ = _loc2_ / 2 + 14 + 28 + 56;
         _loc3_ += _loc1_;
         _loc6_ = new Point(_loc3_,_loc4_);
         _loc7_ = new Point(_loc3_ + _loc1_,_loc4_);
         _loc8_ = new Point(-_loc3_,_loc4_);
         _loc9_ = new Point(-_loc3_ - _loc1_,_loc4_);
         this.drawLine(_loc6_,_loc7_,0,16,KuaFuManager.RANK_GUANJUN,this._leftLinePanel.graphics);
         this.drawLine(_loc8_,_loc9_,16,16,KuaFuManager.RANK_GUANJUN,this._rightLinePanel.graphics);
      }
      
      private function openOtherChar() : void
      {
         clearTimeout(this._time);
         KuaFuManager.getInstance().viewCharInfo(this._guanJunId);
      }
      
      override protected function drawWindowLayout() : void
      {
         super.drawWindowLayout();
         if(closeBtn)
         {
            closeBtn.x = Math.round(background.width - closeBtn.width - 10);
            closeBtn.y = 24;
         }
      }
      
      private function updateTimeView() : void
      {
         var _loc5_:int = 0;
         var _loc6_:String = null;
         var _loc7_:TextArea2 = null;
         var _loc8_:Number = NaN;
         var _loc9_:Number = NaN;
         var _loc10_:Number = NaN;
         var _loc11_:int = 0;
         if(KuaFuManager.getInstance().zhongRenStartTime == 0)
         {
            return;
         }
         var _loc1_:Array = [LangUtil.get("ZHONGREN_SANSHIERQIANG"),LangUtil.get("ZHONGREN_SHILIUQIANG"),LangUtil.get("ZHONGREN_BAUQIANG"),LangUtil.get("ZHONGREN_BANJUESHAI"),LangUtil.get("ZHONGREN_JUESHAI")];
         var _loc2_:int = int(this._timeViews.length);
         var _loc3_:Number = this.zhongRenInfo.roundsBegin;
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_)
         {
            _loc5_ = _loc4_ + 1;
            _loc6_ = this.zhongRenInfo.getStringTime(_loc3_);
            _loc7_ = this._timeViews[_loc4_];
            _loc7_.text = _loc1_[_loc4_] + "\r" + _loc6_;
            _loc8_ = this.zhongRenInfo.fightMiuntes * _loc5_;
            _loc9_ = this.zhongRenInfo.preparationMiuntes * _loc5_;
            _loc10_ = this.zhongRenInfo.roundRestMinutes * _loc5_;
            _loc11_ = _loc8_ + _loc9_ + _loc10_;
            _loc11_ = _loc11_ * 60 * 1000;
            _loc3_ = this.zhongRenInfo.roundsBegin + _loc11_;
            _loc4_++;
         }
      }
      
      private function createLabels() : void
      {
         var _loc2_:MTextInput2 = null;
         var _loc3_:MTextInput2 = null;
         this._leftLabels = new Array();
         this._rightLabel = new Array();
         var _loc1_:int = 0;
         while(_loc1_ < 16)
         {
            _loc2_ = BaseUtil.getTextInput2(16777215);
            _loc3_ = BaseUtil.getTextInput2(16777215);
            _loc2_.enableInput = _loc3_.enableInput = false;
            _loc3_.adjustContent = _loc2_.adjustContent = false;
            _loc3_.width = _loc2_.width = 112;
            _loc2_.x = 82;
            _loc3_.x = width - _loc3_.width - 82;
            _loc3_.y = _loc2_.y = 57 + _loc1_ * 29;
            addChild(_loc2_);
            addChild(_loc3_);
            this._leftLabels.push(_loc2_);
            this._rightLabel.push(_loc3_);
            _loc1_++;
         }
      }
   }
}

