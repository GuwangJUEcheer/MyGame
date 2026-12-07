package com.mxw.uifl.controls.jingMai
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.display.ByteArrayImage;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.Box;
   import com.mxw.uifl.base.controls.MBar;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MToolTip;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.VBox;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.events.PageEvent;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseLoading;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.base.utils.PageComponent;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import com.mxw.uifl.events.CharWindowEvent;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.events.TextEvent;
   import flash.geom.Point;
   import flash.text.StyleSheet;
   import flash.text.TextField;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   import swap.RotateFade;
   
   public class TongshuWindow extends MUIComponent
   {
      
      private var barVisibleArr:Array = [4,4,4,4,6,7,7,8,8,9,9,9,9,9];
      
      private var _box:Box;
      
      private var isLoadEyeBg:Boolean = false;
      
      private var _count:int;
      
      private var _clearTimeOut:int = -1;
      
      private var _curSageData:Object;
      
      private var fulfillTextField:MLabel;
      
      private var _sayField:TextField;
      
      private var exhibitItem:ItemData;
      
      private var _textField:MLabel;
      
      private var btn1:MButton3;
      
      private var btn2:MButton3;
      
      private var btn3:MButton3;
      
      private var btn4:MButton3;
      
      private var btn5:MButton3;
      
      private var btn6:MButton3;
      
      private var btn7:MButton3;
      
      private var eyeBg:ByteArrayImage;
      
      private var _pageButtons2:PageComponent;
      
      private var tooltipBtn:MToolTip;
      
      private var btn8:MButton3;
      
      private var btn9:MButton3;
      
      private var btn10:MButton3;
      
      private var btn11:MButton3;
      
      private var btn12:MButton3;
      
      private var btn13:MButton3;
      
      private var btn14:MButton3;
      
      private var btnArr:Array;
      
      private var _btnBox:VBox;
      
      private var exaltBtn:MButton3;
      
      private var widthBar:int = 40;
      
      private var hgap:int = 4;
      
      private var barArr:Array;
      
      private var rotateFade:RotateFade;
      
      private var bar1:MBar;
      
      private var eyeArr:Array;
      
      private var bar3:MBar;
      
      private var bar4:MBar;
      
      private var bar5:MBar;
      
      private var bar6:MBar;
      
      private var bar7:MBar;
      
      private var bar8:MBar;
      
      private var bar9:MBar;
      
      private var _eyemc:ByteArrayImage;
      
      private var bar2:MBar;
      
      private var widthBtn:int = 70;
      
      private var curEye:DisplayObject;
      
      private var _line:Sprite;
      
      private var _detailInfoSkin:DisplayObject;
      
      private var isLoadEye:Boolean = false;
      
      private var _index:int;
      
      private var barLableArr:Array;
      
      private var curBtn:MButton3;
      
      private var _stage:int;
      
      private var _readOnly:Boolean = false;
      
      public function TongshuWindow()
      {
         super();
      }
      
      public function set readOnly(param1:Boolean) : void
      {
         this._readOnly = param1;
         if(this.exaltBtn)
         {
            this.exaltBtn.visible = !param1;
            this.exaltBtn.enabled = !param1;
         }
         if(this.fulfillTextField && param1)
         {
            this.fulfillTextField.visible = false;
         }
      }
      
      public function get readOnly() : Boolean
      {
         return this._readOnly;
      }
      
      public function updateView(param1:int, param2:int) : void
      {
         this._stage = param1;
         this._count = param2;
         this._curSageData = StringTool.getXielunyanFromType(param1);
         if(this.btnArr[this._stage - 1] != this.curBtn)
         {
            this.setTab(this.btnArr[this._stage - 1] as MButton3);
         }
         this.exhibitItem = ItemFactory.createSingleItem(this._curSageData.levelUp.itemId);
         this.setBarData(this._count);
         this.setCurrentStage();
         this.setSayTextField();
         this.setExaltBtnEnbled();
      }
      
      public function showTongshu() : void
      {
      }
      
      override protected function createChildren() : void
      {
         var _loc10_:StyleSheet = null;
         var _loc14_:Object = null;
         var _loc15_:int = 0;
         if(_loc15_ > 12)
         {
            _loc15_ = 12;
         }
         setSize(421,367);
         setSkin(MPane_background);
         BaseLoading.showLoading(this,338,203,new Point(75,5));
         this.eyeArr = [];
         this._btnBox = new VBox();
         this._btnBox.x = 5;
         this._btnBox.y = 5;
         this._btnBox.setSize(this.widthBtn + 20,200);
         this._btnBox.verticalGap = this.hgap;
         this._btnBox.overShowScrollBar = false;
         this._btnBox.horizontalScrollPolicy = Box.OFF;
         this.btn1 = new MButtonF();
         this.setPositionBtnInBox(this.btn1,this.widthBtn,LangUtil.get("TONGSHU_WINDOW_DANGOUYU"));
         this.btn2 = new MButtonF();
         this.setPositionBtnInBox(this.btn2,this.widthBtn,LangUtil.get("TONGSHU_WINDOW_SHUANGGOUYU"));
         this.btn3 = new MButtonF();
         this.setPositionBtnInBox(this.btn3,this.widthBtn,LangUtil.get("TONGSHU_WINDOW_SANGOUYU"));
         this.btn4 = new MButtonF();
         this.setPositionBtnInBox(this.btn4,this.widthBtn,LangUtil.get("TONGSHU_WINDOW_YUEDU"));
         this.btn5 = new MButtonF();
         this.setPositionBtnInBox(this.btn5,this.widthBtn,LangUtil.get("TONGSHU_WINDOW_TIANZHAO"));
         this.btn6 = new MButtonF();
         this.setPositionBtnInBox(this.btn6,this.widthBtn,"须佐之男一阶段");
         this.btn7 = new MButtonF();
         this.setPositionBtnInBox(this.btn7,this.widthBtn,"须佐之男二阶段");
         this.btn8 = new MButtonF();
         this.setPositionBtnInBox(this.btn8,this.widthBtn,"完全体须佐能乎");
         this.btn9 = new MButtonF();
         this.setPositionBtnInBox(this.btn9,this.widthBtn,LangUtil.get("TONGSHU_WINDOW_YIXIENAZHI"));
         this.btn10 = new MButtonF();
         this.setPositionBtnInBox(this.btn10,this.widthBtn,LangUtil.get("TONGSHU_WINDOW_YONGHENG"));
         this.btn11 = new MButtonF();
         this.setPositionBtnInBox(this.btn11,this.widthBtn,LangUtil.get("轮回眼"));
         this.btn12 = new MButtonF();
         this.setPositionBtnInBox(this.btn12,this.widthBtn,LangUtil.get("六勾玉写轮眼"));
         this.btn13 = new MButtonF();
         this.setPositionBtnInBox(this.btn13,this.widthBtn,LangUtil.get("轮回写轮眼"));
         this.btn14 = new MButtonF();
         this.setPositionBtnInBox(this.btn14,this.widthBtn,LangUtil.get("净眼"));
         this._detailInfoSkin = new MPane_background();
         this._detailInfoSkin.x = UIConfig.BORDER_GAP;
         this._detailInfoSkin.y = this._btnBox.y + this._btnBox.height;
         addChild(this._detailInfoSkin);
         this._textField = BaseUtil.getLabel("",16777215,true);
         this._textField.x = this._detailInfoSkin.x + 6;
         this._textField.y = this._detailInfoSkin.y - 2;
         this._textField.width = this._detailInfoSkin.width;
         this._textField.height = 18;
         addChild(this._textField);
         var _loc1_:MLabel = BaseUtil.getLabel("<font color=\"#ff9100\">" + LangUtil.get("CHARACTOR_HP") + "</font>",16777215,true);
         this.setPositionTextField(_loc1_,this._textField.x,this._textField.y + this._textField.height,this.widthBar);
         this.bar1 = new MBarExpF();
         this.setPositionBar(this.bar1,_loc1_.x + _loc1_.width,_loc1_.y);
         var _loc2_:MLabel = BaseUtil.getLabel("<font color=\"#ff9100\">" + LangUtil.get("CHARACTOR_MP") + "</font>",16777215,true);
         this.setPositionTextField(_loc2_,_loc1_.x,_loc1_.y + _loc1_.height + this.hgap,this.widthBar);
         this.bar2 = new MBarExpF();
         this.setPositionBar(this.bar2,_loc2_.x + _loc2_.width,_loc2_.y);
         var _loc3_:MLabel = BaseUtil.getLabel("<font color=\"#ff9100\">" + LangUtil.get("TONGSHU_WINDOW_GONGJI") + "</font>",16777215,true);
         this.setPositionTextField(_loc3_,_loc2_.x,_loc2_.y + _loc2_.height + this.hgap,this.widthBar);
         this.bar3 = new MBarExpF();
         this.setPositionBar(this.bar3,_loc3_.x + _loc3_.width,_loc3_.y);
         var _loc4_:MLabel = BaseUtil.getLabel("<font color=\"#ff9100\">" + LangUtil.get("TONGSHU_WINDOW_FANGYU") + "</font>",16777215,true);
         this.setPositionTextField(_loc4_,_loc3_.x,_loc3_.y + _loc3_.height + this.hgap,this.widthBar);
         this.bar4 = new MBarExpF();
         this.setPositionBar(this.bar4,_loc4_.x + _loc4_.width,_loc4_.y);
         var _loc5_:MLabel = BaseUtil.getLabel("<font color=\"#ff9100\">" + LangUtil.get("TONGSHU_WINDOW_GONGSU") + "</font>",16777215,true);
         this.setPositionTextField(_loc5_,this.bar1.x + this.bar1.width + 20,_loc1_.y,this.widthBar + 25);
         this.bar5 = new MBarExpF();
         this.setPositionBar(this.bar5,_loc5_.x + _loc5_.width,_loc5_.y);
         var _loc6_:MLabel = BaseUtil.getLabel("<font color=\"#ff9100\">" + LangUtil.get("TONGSHU_WINDOW_YIDONG") + "</font>",16777215,true);
         this.setPositionTextField(_loc6_,_loc5_.x,_loc5_.y + _loc5_.height,this.widthBar + 25);
         this.bar6 = new MBarExpF();
         this.setPositionBar(this.bar6,_loc6_.x + _loc6_.width,_loc6_.y);
         var _loc7_:MLabel = BaseUtil.getLabel("<font color=\"#ff9100\">" + LangUtil.get("TONGSHU_WINDOW_SHOULIJIAN_JILV") + "</font>",16777215,true);
         this.setPositionTextField(_loc7_,_loc6_.x,_loc6_.y + _loc6_.height,this.widthBar + 25);
         this.bar7 = new MBarExpF();
         this.setPositionBar(this.bar7,_loc7_.x + _loc7_.width,_loc7_.y);
         var _loc8_:MLabel = BaseUtil.getLabel("<font color=\"#ff9100\">" + LangUtil.get("TONGSHU_WINDOW_FANTAN_SHANGHAI") + "</font>",16777215,true);
         this.setPositionTextField(_loc8_,_loc7_.x,_loc7_.y + _loc7_.height,this.widthBar + 25);
         this.bar8 = new MBarExpF();
         this.setPositionBar(this.bar8,_loc8_.x + _loc8_.width,_loc8_.y);
         var _loc9_:MLabel = BaseUtil.getLabel("<font color=\"#ff9100\">" + LangUtil.get("TONGSHU_WINDOW_SHANGHAI_JIANMIAN") + "</font>",16777215,true);
         this.setPositionTextField(_loc9_,_loc8_.x,_loc8_.y + _loc8_.height,this.widthBar + 25);
         this.bar9 = new MBarExpF();
         this.setPositionBar(this.bar9,_loc9_.x + _loc9_.width,_loc9_.y);
         this._line = new LineHPicF();
         this._line.x = 0;
         this._line.y = this.bar9.y + this.bar2.height;
         this._line.width = _width;
         addChild(this._line);
         this._box = new Box();
         this._box.x = this._textField.x;
         this._box.y = this._line.y + this._line.height + 2;
         this._box.setSize(298,54);
         _loc10_ = new StyleSheet();
         _loc10_.setStyle("a:link",{"textDecoration":"underline"});
         _loc10_.setStyle("a:hover",{
            "textDecoration":"underline",
            "color":"#FF0000"
         });
         _loc10_.setStyle("a:active",{
            "textDecoration":"underline",
            "color":"#B19B50"
         });
         this._sayField = new TextField();
         this._sayField.x = this._textField.x;
         this._sayField.y = this._line.y + this._line.height + 2;
         this._sayField.styleSheet = _loc10_;
         this._sayField.width = 298;
         this._sayField.height = 54;
         this._sayField.filters = BaseUtil.getGlowFilter();
         this._sayField.selectable = false;
         this._sayField.wordWrap = true;
         this._sayField.multiline = true;
         this._sayField.addEventListener(TextEvent.LINK,this.onLinkTf,false,0,true);
         this._sayField.addEventListener(MouseEvent.MOUSE_OVER,this.onOverTf,false,0,true);
         this._sayField.addEventListener(MouseEvent.MOUSE_OUT,this.onOutTf,false,0,true);
         addChild(this._sayField);
         this.exaltBtn = new MButtonF();
         this.exaltBtn.x = this._box.x + this._box.width - 4;
         this.exaltBtn.y = this._line.y + this._line.height + 2;
         this.exaltBtn.text = LangUtil.get("TONGSHU_WINDOW_TISHENG_XIELUNYAN_JIESHU");
         this.exaltBtn.width = UIConfig.btn_width_seven;
         this.exaltBtn.isScale9Grid = false;
         this.exaltBtn.addEventListener(MouseEvent.CLICK,this.onExaltBtn,false,0,true);
         addChild(this.exaltBtn);
         this.fulfillTextField = BaseUtil.getLabel("<font color=\"#00ff00\">" + LangUtil.get("ACTIVITY_COMPELETE_TEXT") + "</font>",65280,true);
         this.fulfillTextField.visible = false;
         this.setPositionTextField(this.fulfillTextField,this.exaltBtn.x + 10,this.exaltBtn.y,this.widthBar);
         this._pageButtons2 = new PageComponent(0);
         this._pageButtons2.x = this.exaltBtn.x - 12;
         this._pageButtons2.y = this.exaltBtn.y + this.exaltBtn.height;
         this._pageButtons2.firstAndLastBtnVisible = false;
         addChild(this._pageButtons2);
         this._pageButtons2.addEventListener(PageEvent.SET_PAGE,this.page2ChangedHanlder,false,0,true);
         var _loc11_:Object = ImgUtil.getImg(ImgType.UIBmp,"Tongshu");
         var _loc12_:int = 1;
         while(_loc12_ < 16)
         {
            _loc15_ = _loc12_ <= 6 ? _loc12_ : (_loc12_ <= 8 ? 6 : _loc12_ - 2);
            _loc14_ = ObjectAccessor.getFromObject(_loc11_,["eye" + _loc15_,"value"]);
            this._eyemc = new ByteArrayImage();
            this._eyemc.data = _loc14_;
            this._eyemc.origin = ObjectAccessor.getFromObject(_loc11_,["eye" + _loc15_,"origin"]);
            this._eyemc.x = 231;
            this._eyemc.y = 100;
            this.eyeArr.push(this._eyemc);
            _loc12_++;
         }
         this.curEye = this.eyeArr[0];
         this.curEye.visible = false;
         var _loc13_:Object = ObjectAccessor.getFromObject(_loc11_,["bakcground","value"]);
         this.eyeBg = new ByteArrayImage();
         this.eyeBg.data = _loc13_;
         this.eyeBg.x = this._btnBox.x + this.btn1.width + 2;
         this.eyeBg.y = this._btnBox.y;
         addChild(this.eyeBg);
         addChild(this._btnBox);
         if(this.eyeBg.imgReady)
         {
            BaseLoading.hideLoading(this);
            this.curEye.visible = true;
         }
         else
         {
            this.eyeBg.addEventListener(Event.COMPLETE,this.eyeBgComplete,false,0,true);
         }
         this.initView();
         var _temp_16:* = this;
         var _temp_15:* = this.btn1;
         var _temp_14:* = this.btn2;
         var _temp_13:* = this.btn3;
         var _temp_12:* = this.btn4;
         var _temp_11:* = this.btn5;
         var _temp_10:* = this.btn6;
         var _temp_9:* = this.btn7;
         var _temp_8:* = this.btn8;
         var _temp_7:* = this.btn9;
         var _temp_6:* = this.btn10;
         var _temp_5:* = this.btn11;
         var _temp_4:* = this.btn12;
         var _temp_3:* = this.btn13;
         var _temp_2:* = this.btn14;
         var _temp_1:* = new MButtonF();
         this.setPositionBtnInBox(_temp_1,this.widthBtn,"三大瞳术掌握");
         _temp_16.btnArr = [_temp_15,_temp_14,_temp_13,_temp_12,_temp_11,_temp_10,_temp_9,_temp_8,_temp_7,_temp_6,_temp_5,_temp_4,_temp_3,_temp_2,_temp_1];
         this.barArr = [this.bar1,this.bar2,this.bar3,this.bar4,this.bar5,this.bar6,this.bar7,this.bar8,this.bar9];
         this.barLableArr = [_loc1_,_loc2_,_loc3_,_loc4_,_loc5_,_loc6_,_loc7_,_loc8_,_loc9_];
         this.curBtn = this.btnArr[0];
         this.curBtn.enabled = false;
         addChild(this.curEye);
         this.setBarVisible(this.barVisibleArr[0]);
         this.barVisibleArr.push(9);
      }
      
      private function onOverTf(param1:MouseEvent) : void
      {
         this._sayField.addEventListener(MouseEvent.MOUSE_MOVE,this.onMoveTf,false,0,true);
      }
      
      private function updateData(param1:int) : void
      {
         if(param1 + 1 < this._stage)
         {
            this._curSageData = StringTool.getXielunyanFromType(param1 + 1);
            this.setBarData(this._curSageData.levelUp.maxItemCnt);
         }
         else if(param1 + 1 == this._stage)
         {
            this._curSageData = StringTool.getXielunyanFromType(this._stage);
            this.setBarData(this._count);
         }
         else
         {
            this._curSageData = StringTool.getXielunyanFromType(param1 + 1);
            this.setBarData(0);
         }
         this.setCurrentStage();
         this.setSayTextField();
      }
      
      private function removeBtnTip() : void
      {
         if(this.tooltipBtn)
         {
            this.tooltipBtn.removeTip();
            this.tooltipBtn = null;
         }
      }
      
      private function page2ChangedHanlder(param1:PageEvent) : void
      {
         this.setTab(this.btnArr[param1.currentPage - 1] as MButton3);
         this.updateData(this._index);
         this.setExaltBtnEnbled();
      }
      
      private function startMove() : void
      {
         var _loc1_:CharWindowEvent = new CharWindowEvent(CharWindowEvent.STARTMOVE);
         _loc1_.stage = this._stage;
         EventManager.dispatchEvent(_loc1_);
      }
      
      private function setPositionTextField(param1:MLabel, param2:int, param3:int, param4:int) : void
      {
         param1.x = param2;
         param1.y = param3;
         param1.adjustContent = false;
         param1.width = param4;
         param1.height = 18;
         addChild(param1);
      }
      
      private function setPositionBar(param1:MBar, param2:int, param3:int) : void
      {
         param1.x = param2;
         param1.y = param3 + 2;
         param1.width = 121;
         param1.setBarStartXToZero();
         param1.showTitle = false;
         param1.showPercent = false;
         addChild(param1);
      }
      
      private function onExaltBtn(param1:MouseEvent) : void
      {
         if(this._readOnly)
         {
            return;
         }
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this.startMove();
      }
      
      private function setRotateFade(param1:int) : void
      {
         if(Boolean(this.rotateFade) && this.rotateFade.isSwapping)
         {
            this.rotateFade.end();
            this.rotateFade = null;
         }
         this.rotateFade = new RotateFade();
         this.rotateFade.container = this;
         this.rotateFade.target1 = this.curEye;
         this.curEye = this.eyeArr[param1];
         this.rotateFade.target2 = this.curEye;
         this.rotateFade.numCycle = 2;
         this.rotateFade.duration = 2000;
         this.rotateFade.start();
      }
      
      private function setCurrentStage() : void
      {
         this._textField.htmlText = CN.replaceString(LangUtil.get("TONGSHU_WINDOW_CURRENT_JIEDUAN"),this._curSageData.name);
      }
      
      private function createJiachengStr(param1:Object) : String
      {
         var _loc3_:Object = null;
         var _loc2_:String = "";
         for each(_loc3_ in param1.attrs)
         {
            _loc2_ += "<br/>" + ItemFactory.SUB_ATTR_TYPE_NAMES[ItemFactory.SUB_ATTR_TYPE_EN_NAMES.indexOf(_loc3_.type)] + " +" + _loc3_.value;
         }
         return _loc2_;
      }
      
      private function setExaltBtnEnbled() : void
      {
         var _loc1_:int = 0;
         this.removeBtnTip();
         if(this._readOnly)
         {
            this.exaltBtn.visible = false;
            this.exaltBtn.enabled = false;
            this.fulfillTextField.visible = false;
            return;
         }
         if(this.btnArr.indexOf(this.curBtn) < this._stage - 1)
         {
            this.fulfillTextField.visible = true;
            this.exaltBtn.visible = false;
         }
         else if(this.btnArr.indexOf(this.curBtn) == this._stage - 1)
         {
            _loc1_ = int(this._curSageData.levelUp.maxItemCnt);
            if(this._count == _loc1_ && this._stage == 15)
            {
               this.fulfillTextField.visible = true;
               this.exaltBtn.visible = this.exaltBtn.enabled = false;
            }
            else if(this._count == _loc1_)
            {
               this.exaltBtn.enabled = true;
               this.exaltBtn.visible = true;
               this.fulfillTextField.visible = false;
               this.createBtnTip();
            }
            else
            {
               this.exaltBtn.enabled = false;
               this.exaltBtn.visible = true;
               this.fulfillTextField.visible = false;
            }
         }
         else
         {
            this.exaltBtn.enabled = false;
            this.exaltBtn.visible = true;
            this.fulfillTextField.visible = false;
         }
      }
      
      private function setBarData(param1:int) : void
      {
         var _loc6_:Object = null;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:Object = null;
         var _loc10_:int = 0;
         var _loc11_:int = 0;
         var _loc2_:Array = [];
         var _loc3_:Array = [];
         var _loc4_:int = int(this._curSageData.levelUp.maxItemCnt);
         var _loc5_:Object = StringTool.getXielunyanFromType(this._stage - 1);
         if(_loc5_)
         {
            for each(_loc9_ in _loc5_.attrs)
            {
               _loc3_.push(_loc9_);
            }
         }
         for each(_loc6_ in this._curSageData.attrs)
         {
            _loc2_.push(_loc6_);
         }
         _loc7_ = int(_loc2_.length);
         _loc8_ = 0;
         while(_loc8_ < _loc7_)
         {
            if(this.btnArr.indexOf(this.curBtn) < this._stage - 1)
            {
               _loc10_ = int(_loc2_[_loc8_].value);
            }
            else if(this.btnArr.indexOf(this.curBtn) == this._stage - 1)
            {
               _loc11_ = 0;
               if(_loc3_[_loc8_])
               {
                  _loc11_ = int(_loc3_[_loc8_].value);
               }
               _loc10_ = Math.floor(param1 * (_loc2_[_loc8_].value - _loc11_) / _loc4_) + _loc11_;
            }
            else
            {
               _loc10_ = 0;
            }
            this.barArr[_loc8_].setData(_loc10_,_loc2_[_loc8_].value);
            _loc8_++;
         }
      }
      
      private function setSayTextField() : void
      {
         if(this.exhibitItem)
         {
            this.exhibitItem = null;
         }
         this.exhibitItem = ItemFactory.createSingleItem(this._curSageData.levelUp.itemId);
         this._sayField.htmlText = CN.replaceString(LangUtil.get("TONGSHU_WINDOW_SAY_TEXTFIELD"),this._curSageData.levelUp.mobid,this._curSageData.levelUp.mapid,StringTool.getMobString(this._curSageData.levelUp.mobid),StringTool.getItemString(this._curSageData.levelUp.itemId));
      }
      
      private function eyeBgComplete(param1:Event) : void
      {
         this.eyeBg.removeEventListener(Event.COMPLETE,this.eyeBgComplete);
         BaseLoading.hideLoading(this);
         if(this._clearTimeOut != -1)
         {
            clearTimeout(this._clearTimeOut);
            this._clearTimeOut = -1;
         }
         this._clearTimeOut = setTimeout(this.setVisible,500);
      }
      
      private function setPositionBtn(param1:MButton3, param2:int, param3:int, param4:int, param5:String = "") : void
      {
         param1.x = param2;
         param1.y = param3;
         param1.text = param5;
         param1.addEventListener(MouseEvent.CLICK,this.onClickBtn,false,0,true);
         param1.width = param4;
         addChild(param1);
      }
      
      private function setPositionBtnInBox(param1:MButton3, param2:int, param3:String = "") : void
      {
         param1.text = param3;
         param1.addEventListener(MouseEvent.CLICK,this.onClickBtn,false,0,true);
         param1.width = param2;
         this._btnBox.addContentChild(param1);
      }
      
      private function setVisible() : void
      {
         this.curEye.visible = true;
      }
      
      private function onClickBtn(param1:MouseEvent) : void
      {
         this.setTab(param1.target as MButton3);
         this.updateData(this._index);
         this.setExaltBtnEnbled();
         if(TongshuSource.getInstance()._isStartMove)
         {
            this.startMove();
         }
      }
      
      private function createBtnTip() : void
      {
         this.removeBtnTip();
         var _loc1_:Object = StringTool.getXielunyanFromType(this._stage);
         var _loc2_:Object = StringTool.getXielunyanFromType(this._stage + 1);
         var _loc3_:String = StringTool.getItemString(_loc1_.levelUp.itemId);
         var _loc4_:String = _loc2_.name;
         var _loc5_:String = CN.replaceString(LangUtil.get("TONGSHU_WINDOW_TISHENG_BTNTIPS"),_loc3_,_loc4_,this.createJiachengStr(_loc2_));
         this.tooltipBtn = MToolTipText.createToolTip(PopUpMananger.stage,this.exaltBtn,_loc5_);
      }
      
      private function onOutTf(param1:MouseEvent) : void
      {
         this._sayField.removeEventListener(MouseEvent.MOUSE_MOVE,this.onMoveTf);
         API.ui.content.removeItemInfoWindow(null);
      }
      
      private function onLinkTf(param1:TextEvent) : void
      {
         var _loc2_:Array = param1.text.split("|");
         var _loc3_:int = int(_loc2_[0]);
         var _loc4_:int = int(_loc2_[1]);
         API.ui.qusetClickText(2,_loc3_,_loc4_);
      }
      
      private function initView() : void
      {
         this._pageButtons2.reset(15,1);
      }
      
      private function setBarVisible(param1:int) : void
      {
         var _loc2_:int = int(this.barArr.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            if(param1 > _loc3_)
            {
               this.barArr[_loc3_].visible = true;
               this.barLableArr[_loc3_].visible = true;
            }
            else
            {
               this.barArr[_loc3_].visible = false;
               this.barLableArr[_loc3_].visible = false;
            }
            _loc3_++;
         }
      }
      
      private function onMoveTf(param1:MouseEvent) : void
      {
         var _loc2_:String = null;
         var _loc3_:String = this._sayField.text;
         var _loc4_:Point = localToGlobal(new Point(mouseX,mouseY));
         var _loc5_:Point = this._sayField.globalToLocal(_loc4_);
         var _loc6_:int = this._sayField.getCharIndexAtPoint(_loc5_.x,_loc5_.y);
         var _loc7_:int = _loc3_.lastIndexOf("【",_loc6_);
         var _loc8_:int = _loc3_.lastIndexOf("】",_loc6_);
         if(_loc7_ == -1)
         {
            API.ui.content.removeItemInfoWindow(null);
            return;
         }
         if(_loc8_ != -1)
         {
            if(_loc7_ < _loc8_)
            {
               API.ui.content.removeItemInfoWindow(null);
               return;
            }
         }
         var _loc9_:int = _loc3_.indexOf("】",_loc6_);
         var _loc10_:int = _loc3_.indexOf("【",_loc6_);
         if(_loc9_ == -1)
         {
            API.ui.content.removeItemInfoWindow(null);
            return;
         }
         if(_loc10_ != -1)
         {
            if(_loc9_ > _loc10_)
            {
               API.ui.content.removeItemInfoWindow(null);
               return;
            }
         }
         if(_loc2_ == _loc3_.substring(_loc7_ + 1,_loc9_))
         {
            return;
         }
         _loc2_ = _loc3_.substring(_loc7_ + 1,_loc9_);
         if(_loc2_ == this.exhibitItem.name)
         {
            API.ui.content.setItemInfoWindowData(this.exhibitItem);
         }
         else
         {
            API.ui.content.removeItemInfoWindow(null);
         }
      }
      
      private function setTab(param1:MButton3) : void
      {
         if(this.curBtn)
         {
            this.curBtn.enabled = true;
         }
         this.curBtn = param1;
         this.curBtn.enabled = false;
         this._index = this.btnArr.indexOf(param1);
         this.setBarVisible(this.barVisibleArr[this._index]);
         this.setRotateFade(this._index);
         this.updateBackground(this._index);
         this._pageButtons2.currentPage = this._index + 1;
         EyeMasteryPanel.onTab(this,this._index);
      }
      
      private function updateBackground(param1:int) : void
      {
         var _loc4_:int = param1 <= 5 ? param1 : (param1 <= 7 ? 5 : param1 - 2);
         if(_loc4_ > 11)
         {
            _loc4_ = 11;
         }
         var _loc2_:String = _loc4_ >= 8 ? "UIBmp_Tongshu_bakcground" + (_loc4_ - 7) : "UIBmp_Tongshu_bakcground";
         var _loc3_:Object = {
            "swfName":"UIBmp_Tongshu_bakcground",
            "className":_loc2_
         };
         this.eyeBg.data = _loc3_;
      }
      
      override protected function updateDisplayList() : void
      {
         super.updateDisplayList();
         if(this._detailInfoSkin)
         {
            this._detailInfoSkin.width = _width - UIConfig.BORDER_GAP * 2;
            this._detailInfoSkin.height = 155;
         }
         this._textField.width = this._detailInfoSkin.width;
      }
   }
}

