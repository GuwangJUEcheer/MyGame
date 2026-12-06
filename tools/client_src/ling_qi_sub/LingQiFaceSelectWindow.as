package com.mxw.uifl.controls.lingQi
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.SwfLibEvent;
   import com.mxw.common.gameCommon.managers.SwfLibManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.StringTool;
   import com.mxw.net.client.handlers.channel.LingEquipProcessor;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.roles.avatar.CharacterSprite;
   import com.mxw.roles.enums.Action;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;
   
   public class LingQiFaceSelectWindow extends Sprite
   {
      
      private static var _instance:LingQiFaceSelectWindow;
      
      private static var _pendingFaceList:Array;
      
      private static var _pendingColorList:Array;
      
      private static var _loadingFaceSwfState:Object = {};
      
      private static var _loadingFaceSwfUrls:Array = [];
      
      private static var _loadingFaceSwfTotal:int = 0;
      
      private static var _loadingFaceSwfCompleted:int = 0;
      
      private static const WIN_WIDTH:Number = 760;
      
      private static const ITEM_HEIGHT:Number = 28;
      
      private static const PADDING:Number = 12;
      
      private static const COLUMN_GAP:Number = 20;
      
      private static const SECTION_TITLE_HEIGHT:Number = 24;
      
      private static const COLOR_COLUMNS:int = 2;
      
      private static const PREVIEW_BOX_MIN_HEIGHT:Number = 250;
      
      private var _background:DisplayObject;
      
      private var _titleLabel:MLabel;
      
      private var _closeBtn:DisplayObject;
      
      private var _listContainer:Sprite;
      
      private var _okBtn:MButton3;
      
      private var _faceList:Array;
      
      private var _colorList:Array;
      
      private var _checkBoxes:Array;
      
      private var _colorCheckBoxes:Array;
      
      private var _selectedFaceId:int = -1;
      
      private var _selectedColorId:int = 0;
      
      private var _pulseEffectCheckBox:MCheckBox;
      
      private var _glowEffectCheckBox:MCheckBox;
      
      private var _sweepEffectCheckBox:MCheckBox;
      
      private var _sparkleEffectCheckBox:MCheckBox;
      
      private var _trailEffectCheckBox:MCheckBox;
      
      private var _auraEffectCheckBox:MCheckBox;
      
      private var _particlesEffectCheckBox:MCheckBox;
      
      private var _outlineEffectCheckBox:MCheckBox;
      
      private var _emberEffectCheckBox:MCheckBox;
      
      private var _mistEffectCheckBox:MCheckBox;
      
      private var _dualSweepEffectCheckBox:MCheckBox;
      
      private var _rippleEffectCheckBox:MCheckBox;
      
      private var _selectedPulseEffect:Boolean = false;
      
      private var _selectedGlowEffect:Boolean = false;
      
      private var _selectedSweepEffect:Boolean = false;
      
      private var _selectedSparkleEffect:Boolean = false;
      
      private var _selectedTrailEffect:Boolean = false;
      
      private var _selectedAuraEffect:Boolean = false;
      
      private var _selectedParticlesEffect:Boolean = false;
      
      private var _selectedOutlineEffect:Boolean = false;
      
      private var _selectedEmberEffect:Boolean = false;
      
      private var _selectedMistEffect:Boolean = false;
      
      private var _selectedDualSweepEffect:Boolean = false;
      
      private var _selectedRippleEffect:Boolean = false;
      
      private var _originPulseEffect:Boolean = false;
      
      private var _originGlowEffect:Boolean = false;
      
      private var _originSweepEffect:Boolean = false;
      
      private var _originSparkleEffect:Boolean = false;
      
      private var _originTrailEffect:Boolean = false;
      
      private var _originAuraEffect:Boolean = false;
      
      private var _originParticlesEffect:Boolean = false;
      
      private var _originOutlineEffect:Boolean = false;
      
      private var _originEmberEffect:Boolean = false;
      
      private var _originMistEffect:Boolean = false;
      
      private var _originDualSweepEffect:Boolean = false;
      
      private var _originRippleEffect:Boolean = false;
      
      private var _faceRequestSubmitted:Boolean = false;
      
      private var _colorRequestSubmitted:Boolean = false;
      
      private var _previewContainer:Sprite;
      
      private var _previewSprite:CharacterSprite;
      
      private var _previewTickRegistered:Boolean = false;
      
      public function LingQiFaceSelectWindow()
      {
         super();
         this._checkBoxes = [];
         this._colorCheckBoxes = [];
         this.createChildren();
      }
      
      public static function showWindow(param1:Array, param2:Array) : void
      {
         var _loc3_:Array = collectMissingFaceSwfUrls(param1);
         if(_loc3_.length > 0)
         {
            beginLoadingAndShow(param1,param2,_loc3_);
            return;
         }
         showWindowAfterLoad(param1,param2);
      }
      
      private static function showWindowAfterLoad(param1:Array, param2:Array) : void
      {
         if(_instance)
         {
            _instance.destroy();
         }
         _instance = new LingQiFaceSelectWindow();
         _instance.setData(param1,param2);
         PopUpMananger.centerWindow(_instance,true);
         forceCenterWindow(_instance);
      }
      
      private static function forceCenterWindow(param1:LingQiFaceSelectWindow) : void
      {
         if(!param1)
         {
            return;
         }
         param1.x = Math.round((Config.STAGE_WIDTH - WIN_WIDTH) / 2);
         param1.y = Math.round((Config.STAGE_HEIGHT - param1._background.height) / 2);
      }
      
      private static function beginLoadingAndShow(param1:Array, param2:Array, param3:Array) : void
      {
         var _loc4_:String = null;
         var _loc5_:SwfLibManager = SwfLibManager.getInstance();
         cleanupLoadingHooks();
         _pendingFaceList = param1;
         _pendingColorList = param2;
         _loadingFaceSwfUrls = param3.concat();
         _loadingFaceSwfState = {};
         _loadingFaceSwfTotal = _loadingFaceSwfUrls.length;
         _loadingFaceSwfCompleted = 0;
         _loc5_.addEventListener(SwfLibEvent.SWF_COMPLETE,onLoadingSwfComplete,false,0,true);
         _loc5_.addEventListener(SwfLibEvent.SWF_ERROR,onLoadingSwfComplete,false,0,true);
         _loc5_.addEventListener(SwfLibEvent.SWF_PROGRESS,onLoadingSwfProgress,false,0,true);
         for each(_loc4_ in _loadingFaceSwfUrls)
         {
            if(_loc5_.hasSWfLoaded(_loc4_) == 2)
            {
               _loadingFaceSwfState[_loc4_] = 2;
               var _loc9_:int = int(_loadingFaceSwfCompleted + 1);
               _loadingFaceSwfCompleted = _loc9_;
            }
            else
            {
               _loadingFaceSwfState[_loc4_] = 1;
               _loc5_.addSwfToLoad(_loc4_,true,false,true);
            }
         }
         updateLoadingProgress();
         if(_loadingFaceSwfCompleted >= _loadingFaceSwfTotal)
         {
            finishLoadingAndShow();
         }
      }
      
      private static function cleanupLoadingHooks() : void
      {
         var _loc1_:SwfLibManager = SwfLibManager.getInstance();
         _loc1_.removeEventListener(SwfLibEvent.SWF_COMPLETE,onLoadingSwfComplete);
         _loc1_.removeEventListener(SwfLibEvent.SWF_ERROR,onLoadingSwfComplete);
         _loc1_.removeEventListener(SwfLibEvent.SWF_PROGRESS,onLoadingSwfProgress);
      }
      
      private static function finishLoadingAndShow() : void
      {
         cleanupLoadingHooks();
         showWindowAfterLoad(_pendingFaceList,_pendingColorList);
         _pendingFaceList = null;
         _pendingColorList = null;
         _loadingFaceSwfState = {};
         _loadingFaceSwfUrls = [];
         _loadingFaceSwfTotal = 0;
         _loadingFaceSwfCompleted = 0;
      }
      
      private static function onLoadingSwfComplete(param1:Event) : void
      {
         var _loc2_:SwfLibEvent = param1 as SwfLibEvent;
         if(!_loc2_ || !_loadingFaceSwfState || _loadingFaceSwfState[_loc2_.swfUrl] !== 1)
         {
            return;
         }
         _loadingFaceSwfState[_loc2_.swfUrl] = 2;
         var _loc4_:int = int(_loadingFaceSwfCompleted + 1);
         _loadingFaceSwfCompleted = _loc4_;
         updateLoadingProgress();
         if(_loadingFaceSwfCompleted >= _loadingFaceSwfTotal)
         {
            finishLoadingAndShow();
         }
      }
      
      private static function onLoadingSwfProgress(param1:Event) : void
      {
      }
      
      private static function updateLoadingProgress() : void
      {
      }
      
      private static function collectFaceSwfUrls(param1:Array) : Array
      {
         var _loc2_:Array = [];
         var _loc3_:Object = {};
         var _loc4_:Object = null;
         var _loc5_:String = null;
         if(!param1)
         {
            return _loc2_;
         }
         for each(_loc4_ in param1)
         {
            if(_loc4_ && int(_loc4_.faceId) > 0)
            {
               _loc5_ = getFaceSwfUrlByFaceId(int(_loc4_.faceId));
               if(_loc5_ && !_loc3_[_loc5_])
               {
                  _loc3_[_loc5_] = true;
                  _loc2_.push(_loc5_);
               }
            }
         }
         return _loc2_;
      }
      
      private static function collectMissingFaceSwfUrls(param1:Array) : Array
      {
         var _loc2_:Array = [];
         var _loc3_:Object = {};
         var _loc4_:Object = null;
         var _loc5_:String = null;
         var _loc6_:Object = null;
         var _loc7_:String = null;
         var _loc8_:SwfLibManager = SwfLibManager.getInstance();
         if(!param1)
         {
            return _loc2_;
         }
         for each(_loc4_ in param1)
         {
            if(_loc4_ && int(_loc4_.faceId) > 0 && int(_loc4_.faceId) != 11000000)
            {
               _loc6_ = ImgUtil.getImg(ImgType.M_Char,int(_loc4_.faceId),false);
               _loc5_ = getFaceSwfUrlByFaceId(int(_loc4_.faceId));
               _loc7_ = findFaceClassName(_loc6_);
               if(_loc5_ && _loc7_ && !_loc8_.hasPicLoaded(_loc7_) && !_loc3_[_loc5_])
               {
                  _loc3_[_loc5_] = true;
                  _loc2_.push(_loc5_);
               }
            }
         }
         return _loc2_;
      }
      
      private static function getFaceSwfUrlByFaceId(param1:int) : String
      {
         var _loc2_:Object = null;
         var _loc3_:String = null;
         if(param1 <= 0)
         {
            return null;
         }
         _loc2_ = ImgUtil.getImg(ImgType.M_Char,param1,false);
         _loc3_ = findFaceSwfName(_loc2_);
         if(!_loc3_)
         {
            return null;
         }
         return ImgUtil.getFullSwfName(_loc3_);
      }
      
      private static function findFaceSwfName(param1:Object) : String
      {
         return findFaceValue(param1,"swfName");
      }
      
      private static function findFaceClassName(param1:Object) : String
      {
         return findFaceValue(param1,"className");
      }
      
      private static function findFaceValue(param1:Object, param2:String) : String
      {
         var _loc3_:Object = null;
         var _loc4_:int = 1;
         var _loc5_:* = null;
         var _loc6_:* = null;
         if(!param1)
         {
            return null;
         }
         while(_loc4_ < Action.ActionName.length)
         {
            _loc3_ = ObjectAccessor.getFromObject(param1,Action.ActionName[_loc4_]);
            if(_loc3_)
            {
               for(_loc5_ in _loc3_)
               {
                  _loc6_ = ObjectAccessor.getFromObject(_loc3_,[_loc5_,"body","value",param2]);
                  if(_loc6_ != null)
                  {
                     return String(_loc6_);
                  }
               }
            }
            _loc4_++;
         }
         return null;
      }
      
      private function createChildren() : void
      {
         this._background = new FamillyPopupWindowSkin();
         this._background.width = WIN_WIDTH;
         addChild(this._background);
         this._titleLabel = BaseUtil.getLabel("灵器外观选择");
         this._titleLabel.bold = true;
         this._titleLabel.y = 4;
         this._titleLabel.x = (WIN_WIDTH - this._titleLabel.width) / 2;
         addChild(this._titleLabel);
         this._closeBtn = new MWindowCloseBtnF();
         this._closeBtn.x = WIN_WIDTH - this._closeBtn.width - 7;
         this._closeBtn.y = 2;
         this._closeBtn.addEventListener(MouseEvent.CLICK,this.onCloseClick);
         addChild(this._closeBtn);
         this._listContainer = new Sprite();
         this._listContainer.x = PADDING;
         this._listContainer.y = 28;
         addChild(this._listContainer);
         this._okBtn = new MButtonF();
         this._okBtn.isScale9Grid = true;
         this._okBtn.text = CN.COMMON_OK;
         this._okBtn.addEventListener(MouseEvent.CLICK,this.onOkClick);
         addChild(this._okBtn);
      }
      
      public function setData(param1:Array, param2:Array) : void
      {
         this._faceList = param1;
         this._colorList = param2;
         this._selectedFaceId = API.dataCenter.stats.lingFace;
         this._selectedColorId = API.dataCenter.stats.lingQiColor;
         this._originPulseEffect = UIConfig.lingQiEffectPulseEnabled;
         this._originGlowEffect = UIConfig.lingQiEffectGlowEnabled;
         this._originSweepEffect = UIConfig.lingQiEffectSweepEnabled;
         this._originSparkleEffect = UIConfig.lingQiEffectSparkleEnabled;
         this._originTrailEffect = false;
         this._originAuraEffect = false;
         this._originParticlesEffect = false;
         this._originOutlineEffect = false;
         this._originEmberEffect = false;
         this._originMistEffect = UIConfig.lingQiEffectMistEnabled;
         this._originDualSweepEffect = false;
         this._originRippleEffect = false;
         this._selectedPulseEffect = this._originPulseEffect;
         this._selectedGlowEffect = this._originGlowEffect;
         this._selectedSweepEffect = this._originSweepEffect;
         this._selectedSparkleEffect = this._originSparkleEffect;
         this._selectedTrailEffect = false;
         this._selectedAuraEffect = false;
         this._selectedParticlesEffect = false;
         this._selectedOutlineEffect = false;
         this._selectedEmberEffect = false;
         this._selectedMistEffect = this._originMistEffect;
         this._selectedDualSweepEffect = false;
         this._selectedRippleEffect = false;
         this._faceRequestSubmitted = false;
         this._colorRequestSubmitted = false;
         this._titleLabel.text = !param1 || param1.length == 0 ? "副灵器" : "灵器外观选择";
         this._titleLabel.x = (WIN_WIDTH - this._titleLabel.width) / 2;
         this.buildList();
      }
      
      private function buildList() : void
      {
         var availableWidth:Number = 0;
         var columnWidth:Number = 0;
         var leftColumn:Sprite = null;
         var middleColumn:Sprite = null;
         var rightColumn:Sprite = null;
         var leftHeight:Number = 0;
         var middleHeight:Number = 0;
         var rightHeight:Number = 0;
         var contentHeight:Number = 0;
         var bottomY:Number = 0;
         while(this._listContainer.numChildren > 0)
         {
            this._listContainer.removeChildAt(0);
         }
         this._checkBoxes = [];
         this._colorCheckBoxes = [];
         this._listContainer.mouseChildren = true;
         availableWidth = WIN_WIDTH - PADDING * 2 - COLUMN_GAP * 2;
         columnWidth = Math.floor(availableWidth / 3);
         leftColumn = new Sprite();
         middleColumn = new Sprite();
         rightColumn = new Sprite();
         leftColumn.x = 0;
         middleColumn.x = columnWidth + COLUMN_GAP;
         rightColumn.x = (columnWidth + COLUMN_GAP) * 2;
         this._listContainer.addChild(leftColumn);
         this._listContainer.addChild(middleColumn);
         this._listContainer.addChild(rightColumn);
         if(this._faceList && this._faceList.length > 0)
         {
            leftHeight = this.buildFaceColumn(leftColumn,columnWidth);
            middleHeight = this.buildColorColumn(middleColumn,columnWidth);
            rightHeight = this.buildEffectColumn(rightColumn,columnWidth);
            contentHeight = Math.max(leftHeight,middleHeight,rightHeight);
            this._listContainer.addChild(this.createVerticalDivider(columnWidth + COLUMN_GAP / 2,contentHeight));
            this._listContainer.addChild(this.createVerticalDivider(columnWidth * 2 + COLUMN_GAP * 1.5,contentHeight));
            contentHeight += 14;
         }
         contentHeight += this.buildSubSection(contentHeight,availableWidth + COLUMN_GAP * 2);
         bottomY = this._listContainer.y + contentHeight + 14;
         this._okBtn.x = (WIN_WIDTH - this._okBtn.width) / 2;
         this._okBtn.y = bottomY;
         this._okBtn.visible = true;
         this._background.height = bottomY + this._okBtn.height + 12;
      }
      
      private function buildSubSection(param1:Number, param2:Number) : Number
      {
         var _loc3_:Number = param1;
         var _loc4_:TextField = this.createSectionTitle("副灵器（第二件灵器，只提供技能等级加成）");
         _loc4_.width = param2;
         _loc4_.x = this.getCenteredTitleX(param2,_loc4_);
         _loc4_.y = _loc3_;
         this._listContainer.addChild(_loc4_);
         _loc3_ += SECTION_TITLE_HEIGHT + 8;
         var _loc5_:Boolean = LingEquipProcessor.subItemId > 0;
         this.addSubRow(_loc3_,"当前副格：" + (_loc5_ ? StringTool.getItemString(LingEquipProcessor.subItemId) : "空"),_loc5_ ? "卸下" : null,0,this.onSubUnequipClick);
         _loc3_ += 34;
         var _loc6_:TextField = this.createTextField("背包里的灵器：",16763955);
         _loc6_.y = _loc3_;
         this._listContainer.addChild(_loc6_);
         _loc3_ += 26;
         var _loc7_:Array = LingEquipProcessor.subBag;
         if(!_loc7_ || _loc7_.length == 0)
         {
            this.addSubRow(_loc3_,"背包里没有灵器",null,0,null);
            return _loc3_ + 30 - param1;
         }
         var _loc8_:int = 0;
         while(_loc8_ < _loc7_.length)
         {
            this.addSubRow(_loc3_,StringTool.getItemString(int(_loc7_[_loc8_].itemId)),"装备到副格",int(_loc7_[_loc8_].slot),this.onSubEquipClick);
            _loc3_ += 34;
            _loc8_++;
         }
         return _loc3_ - param1;
      }
      
      private function addSubRow(param1:Number, param2:String, param3:String, param4:int, param5:Function) : void
      {
         var _loc6_:TextField = this.createTextField(param2,16777215);
         _loc6_.width = 320;
         _loc6_.y = param1 + 4;
         this._listContainer.addChild(_loc6_);
         if(param3 != null)
         {
            var _loc7_:MButtonF = new MButtonF();
            _loc7_.isScale9Grid = true;
            _loc7_.text = param3;
            _loc7_.width = 100;
            _loc7_.name = String(param4);
            _loc7_.x = 340;
            _loc7_.y = param1;
            _loc7_.addEventListener(MouseEvent.CLICK,param5);
            this._listContainer.addChild(_loc7_);
         }
      }
      
      private function onSubEquipClick(param1:MouseEvent) : void
      {
         if(LingEquipProcessor.current)
         {
            LingEquipProcessor.current.requestLingQiSubEquip(int(param1.currentTarget.name));
         }
      }
      
      private function onSubUnequipClick(param1:MouseEvent) : void
      {
         if(LingEquipProcessor.current)
         {
            LingEquipProcessor.current.requestLingQiSubUnequip();
         }
      }
      
      private function buildFaceColumn(param1:Sprite, param2:Number) : Number
      {
         var _loc3_:Number = 0;
         var _loc4_:TextField = this.createSectionTitle("灵器外观");
         _loc4_.width = param2;
         _loc4_.x = this.getCenteredTitleX(param2,_loc4_);
         param1.addChild(_loc4_);
         _loc3_ += SECTION_TITLE_HEIGHT;
         if(!this._faceList || this._faceList.length == 0)
         {
            var _loc5_:TextField = this.createTextField("暂无可用外观",13421772);
            _loc5_.width = param2;
            _loc5_.y = _loc3_;
            param1.addChild(_loc5_);
            return _loc3_ + 24;
         }
         var _loc6_:int = 0;
         while(_loc6_ < this._faceList.length)
         {
            var _loc7_:Sprite = this.createFaceRow(this._faceList[_loc6_],_loc6_,param2);
            _loc7_.y = _loc3_;
            param1.addChild(_loc7_);
            _loc3_ += ITEM_HEIGHT;
            _loc6_++;
         }
         _loc3_ += 10;
         this._previewContainer = this.createPreviewArea(param2,PREVIEW_BOX_MIN_HEIGHT);
         this._previewContainer.y = _loc3_ + 42;
         param1.addChild(this._previewContainer);
         this.refreshPreviewArea();
         return _loc3_ + PREVIEW_BOX_MIN_HEIGHT;
      }
      
      private function createPreviewArea(param1:Number, param2:Number) : Sprite
      {
         var _loc3_:Sprite = new Sprite();
         var _loc4_:TextField = this.createSectionTitle("外观预览");
         var _loc5_:Sprite = new Sprite();
         _loc3_.mouseEnabled = false;
         _loc3_.mouseChildren = false;
         _loc4_.width = param1;
         _loc4_.x = this.getCenteredTitleX(param1,_loc4_);
         _loc3_.addChild(_loc4_);
         _loc5_.y = SECTION_TITLE_HEIGHT;
         _loc5_.graphics.beginFill(1183760,0.55);
         _loc5_.graphics.lineStyle(1,6715272,0.9);
         _loc5_.graphics.drawRoundRect(0,0,param1 - 4,param2 - SECTION_TITLE_HEIGHT,10,10);
         _loc5_.graphics.endFill();
         _loc3_.addChild(_loc5_);
         return _loc3_;
      }
      
      private function refreshPreviewArea() : void
      {
         var _loc1_:Sprite = null;
         if(!this._previewContainer)
         {
            return;
         }
         while(this._previewContainer.numChildren > 2)
         {
            this._previewContainer.removeChildAt(2);
         }
         _loc1_ = new Sprite();
         _loc1_.y = SECTION_TITLE_HEIGHT;
         this._previewContainer.addChild(_loc1_);
         try
         {
            this.createOrUpdatePreviewSprite(_loc1_);
         }
         catch(e:Error)
         {
         }
      }
      
      private function createOrUpdatePreviewSprite(param1:Sprite) : void
      {
         if(!this._previewSprite)
         {
            this._previewSprite = API.characterHandler.getCharAliveLookJustFace(API.dataCenter.stats.face) as CharacterSprite;
            if(this._previewSprite)
            {
               this._previewSprite.mouseEnabled = false;
               this._previewSprite.mouseChildren = false;
               this._previewSprite.setAction(Action.stand);
               this._previewSprite.render();
               this._previewSprite.play();
            }
         }
         if(!this._previewSprite)
         {
            return;
         }
         if(this._previewSprite.parent && this._previewSprite.parent != param1)
         {
            this._previewSprite.parent.removeChild(this._previewSprite);
         }
         this._previewSprite.x = 92;
         this._previewSprite.y = 226;
         param1.addChild(this._previewSprite);
         this.registerPreviewTick();
         this.updatePreviewSpriteAppearance();
      }
      
      private function updatePreviewSpriteAppearance() : void
      {
         if(!this._previewSprite)
         {
            return;
         }
         this.applySelectedEffectsToConfig();
         this._previewSprite.lingQiFace = this._selectedFaceId;
         this._previewSprite.lingQiColor = this._selectedColorId;
         this._previewSprite.refreshLingQiAppearance();
      }
      
      private function registerPreviewTick() : void
      {
         if(this._previewSprite && !this._previewTickRegistered)
         {
            try
            {
               if(API.customHander)
               {
                  API.customHander.addTick(this._previewSprite);
                  this._previewTickRegistered = true;
               }
            }
            catch(e:Error)
            {
               this._previewTickRegistered = false;
            }
         }
      }
      
      private function unregisterPreviewTick() : void
      {
         if(this._previewSprite && this._previewTickRegistered)
         {
            try
            {
               if(API.customHander)
               {
                  API.customHander.removeTick(this._previewSprite);
               }
            }
            catch(e:Error)
            {
            }
            this._previewTickRegistered = false;
         }
      }
      
      private function buildColorColumn(param1:Sprite, param2:Number) : Number
      {
         var _loc3_:Number = 0;
         var _loc4_:Number = 0;
         var _loc5_:TextField = this.createSectionTitle("灵器颜色");
         _loc5_.width = param2;
         _loc5_.x = this.getCenteredTitleX(param2,_loc5_);
         param1.addChild(_loc5_);
         _loc3_ += SECTION_TITLE_HEIGHT;
         var _loc6_:TextField = this.createTextField("点击立即预览，点击确定后保存",10066329);
         _loc6_.width = _loc6_.textWidth + 8;
         _loc6_.x = Math.max(0,(param2 - _loc6_.width) / 2);
         _loc6_.y = _loc3_ - 2;
         param1.addChild(_loc6_);
         _loc3_ += 20;
         if(!this._colorList || this._colorList.length == 0)
         {
            var _loc7_:TextField = this.createTextField("暂无可用颜色",13421772);
            _loc7_.width = param2;
            _loc7_.y = _loc3_;
            param1.addChild(_loc7_);
            return _loc3_ + 24;
         }
         _loc4_ = Math.floor((param2 - 8) / COLOR_COLUMNS);
         var _loc8_:int = 0;
         while(_loc8_ < this._colorList.length)
         {
            var _loc9_:Sprite = this.createColorRow(this._colorList[_loc8_],_loc4_);
            _loc9_.x = _loc8_ % COLOR_COLUMNS * _loc4_;
            _loc9_.y = _loc3_ + int(_loc8_ / COLOR_COLUMNS) * ITEM_HEIGHT;
            param1.addChild(_loc9_);
            _loc8_++;
         }
         return _loc3_ + int(Math.ceil(this._colorList.length / COLOR_COLUMNS)) * ITEM_HEIGHT;
      }
      
      private function buildEffectColumn(param1:Sprite, param2:Number) : Number
      {
         var _loc3_:Number = 0;
         var _loc4_:TextField = this.createSectionTitle("灵器特效");
         _loc4_.width = param2;
         _loc4_.x = this.getCenteredTitleX(param2,_loc4_);
         param1.addChild(_loc4_);
         _loc3_ += SECTION_TITLE_HEIGHT;
         var _loc5_:Array = [{
            "label":"呼吸明暗",
            "selected":this._selectedPulseEffect,
            "handler":this.onPulseEffectCheckBoxClick,
            "key":"pulse"
         },{
            "label":"外发辉光",
            "selected":this._selectedGlowEffect,
            "handler":this.onGlowEffectCheckBoxClick,
            "key":"glow"
         },{
            "label":"斜向流光",
            "selected":this._selectedSweepEffect,
            "handler":this.onSweepEffectCheckBoxClick,
            "key":"sweep"
         },{
            "label":"边缘星闪",
            "selected":this._selectedSparkleEffect,
            "handler":this.onSparkleEffectCheckBoxClick,
            "key":"sparkle"
         },{
            "label":"雾化底辉",
            "selected":this._selectedMistEffect,
            "handler":this.onMistEffectCheckBoxClick,
            "key":"mist"
         }];
         var _loc6_:int = 0;
         while(_loc6_ < _loc5_.length)
         {
            var _loc7_:Sprite = new Sprite();
            var _loc8_:MCheckBox = this.createEffectCheckBox(_loc5_[_loc6_].label,_loc5_[_loc6_].selected,_loc5_[_loc6_].handler);
            _loc7_.addChild(_loc8_);
            _loc7_.y = _loc3_;
            param1.addChild(_loc7_);
            if(_loc5_[_loc6_].key == "pulse")
            {
               this._pulseEffectCheckBox = _loc8_;
            }
            else if(_loc5_[_loc6_].key == "glow")
            {
               this._glowEffectCheckBox = _loc8_;
            }
            else if(_loc5_[_loc6_].key == "sweep")
            {
               this._sweepEffectCheckBox = _loc8_;
            }
            else if(_loc5_[_loc6_].key == "sparkle")
            {
               this._sparkleEffectCheckBox = _loc8_;
            }
            else if(_loc5_[_loc6_].key == "mist")
            {
               this._mistEffectCheckBox = _loc8_;
            }
            _loc3_ += ITEM_HEIGHT;
            _loc6_++;
         }
         return _loc3_;
      }
      
      private function createVerticalDivider(param1:Number, param2:Number) : Sprite
      {
         var _loc3_:Sprite = new Sprite();
         _loc3_.x = param1;
         _loc3_.y = 4;
         _loc3_.graphics.lineStyle(1,6715272,0.8);
         _loc3_.graphics.moveTo(0,0);
         _loc3_.graphics.lineTo(0,Math.max(24,param2 - 8));
         return _loc3_;
      }
      
      private function createSectionTitle(param1:String) : TextField
      {
         var _loc2_:TextField = new TextField();
         _loc2_.defaultTextFormat = new TextFormat(CN.COMMON_FONT,13,16763955,true);
         _loc2_.text = param1;
         _loc2_.height = SECTION_TITLE_HEIGHT;
         _loc2_.mouseEnabled = false;
         _loc2_.selectable = false;
         return _loc2_;
      }
      
      private function getCenteredTitleX(param1:Number, param2:TextField) : Number
      {
         var _loc3_:Number = param2.textWidth + 6;
         param2.width = _loc3_;
         return Math.max(0,(param1 - _loc3_) / 2);
      }
      
      private function createFaceRow(param1:Object, param2:int, param3:Number) : Sprite
      {
         var row:Sprite = new Sprite();
         var unlocked:Boolean = Boolean(param1.unlocked);
         var displayName:String = param1.name;
         if(!unlocked)
         {
            displayName += "  (需写轮眼" + param1.requiredStage + "阶)";
         }
         var cb:MCheckBox = new MCheckBoxF();
         cb.isScale9Grid = true;
         cb.text = displayName;
         cb.x = 0;
         cb.y = 2;
         cb.width = param3;
         cb.name = param1.faceId;
         cb.selected = this._selectedFaceId == param1.faceId;
         if(unlocked)
         {
            cb.upTextColor = 16777215;
            cb.addEventListener(MouseEvent.CLICK,this.onCheckBoxClick);
         }
         else
         {
            cb.upTextColor = 6710886;
            cb.enabled = false;
         }
         row.addChild(cb);
         this._checkBoxes.push(cb);
         return row;
      }
      
      private function createColorRow(param1:Object, param2:Number) : Sprite
      {
         var row:Sprite = new Sprite();
         var colorPreview:uint = this.resolveColorPreview(param1);
         row.graphics.beginFill(2105376,0.55);
         row.graphics.drawRoundRect(0,2,param2 - 6,22,6,6);
         row.graphics.endFill();
         row.graphics.beginFill(colorPreview,1);
         row.graphics.drawRoundRect(4,7,12,12,4,4);
         row.graphics.endFill();
         var cb:MCheckBox = new MCheckBoxF();
         cb.isScale9Grid = true;
         cb.text = param1.name;
         cb.x = 20;
         cb.y = 2;
         cb.width = param2 - 22;
         cb.name = param1.id;
         cb.selected = this._selectedColorId == param1.id;
         cb.upTextColor = 16777215;
         cb.addEventListener(MouseEvent.CLICK,this.onColorCheckBoxClick);
         row.addChild(cb);
         this._colorCheckBoxes.push(cb);
         return row;
      }
      
      private function resolveColorPreview(param1:Object) : uint
      {
         var _loc2_:Number = isNaN(Number(param1.redMul)) ? 1 : Number(param1.redMul);
         var _loc3_:Number = isNaN(Number(param1.greenMul)) ? 1 : Number(param1.greenMul);
         var _loc4_:Number = isNaN(Number(param1.blueMul)) ? 1 : Number(param1.blueMul);
         var _loc5_:int = isNaN(Number(param1.redOffset)) ? 0 : int(param1.redOffset);
         var _loc6_:int = isNaN(Number(param1.greenOffset)) ? 0 : int(param1.greenOffset);
         var _loc7_:int = isNaN(Number(param1.blueOffset)) ? 0 : int(param1.blueOffset);
         var _loc8_:int = Math.max(0,Math.min(255,int(_loc2_ * 90 + _loc5_)));
         var _loc9_:int = Math.max(0,Math.min(255,int(_loc3_ * 90 + _loc6_)));
         var _loc10_:int = Math.max(0,Math.min(255,int(_loc4_ * 90 + _loc7_)));
         return uint(_loc8_ << 16 | _loc9_ << 8 | _loc10_);
      }
      
      private function createEffectCheckBox(param1:String, param2:Boolean, param3:Function) : MCheckBox
      {
         var _loc4_:MCheckBox = new MCheckBoxF();
         _loc4_.isScale9Grid = true;
         _loc4_.text = param1;
         _loc4_.x = 0;
         _loc4_.y = 2;
         _loc4_.selected = param2;
         _loc4_.upTextColor = 16777215;
         _loc4_.addEventListener(MouseEvent.CLICK,param3);
         return _loc4_;
      }
      
      private function onCheckBoxClick(param1:MouseEvent) : void
      {
         var clickedCb:MCheckBox = param1.currentTarget as MCheckBox;
         var newFaceId:int = 0;
         if(!clickedCb)
         {
            return;
         }
         var i:int = 0;
         while(i < this._checkBoxes.length)
         {
            var cb:MCheckBox = this._checkBoxes[i];
            cb.selected = cb == clickedCb;
            i++;
         }
         newFaceId = int(clickedCb.name);
         this._selectedFaceId = newFaceId;
         this.tryApplyCurrentPreview();
      }
      
      private function onColorCheckBoxClick(param1:MouseEvent) : void
      {
         var clickedCb:MCheckBox = param1.currentTarget as MCheckBox;
         var newColorId:int = 0;
         if(!clickedCb)
         {
            return;
         }
         var i:int = 0;
         while(i < this._colorCheckBoxes.length)
         {
            var cb:MCheckBox = this._colorCheckBoxes[i];
            cb.selected = cb == clickedCb;
            i++;
         }
         newColorId = int(clickedCb.name);
         if(this._selectedColorId == newColorId && API.dataCenter.stats.lingQiColor == newColorId)
         {
            return;
         }
         this._selectedColorId = newColorId;
         this.tryApplyCurrentPreview();
      }
      
      private function onPulseEffectCheckBoxClick(param1:MouseEvent) : void
      {
         if(!this._pulseEffectCheckBox)
         {
            return;
         }
         this._selectedPulseEffect = this._pulseEffectCheckBox.selected;
         this.applySelectedEffectsToConfig();
         this.tryApplyCurrentPreview();
      }
      
      private function onGlowEffectCheckBoxClick(param1:MouseEvent) : void
      {
         if(!this._glowEffectCheckBox)
         {
            return;
         }
         this._selectedGlowEffect = this._glowEffectCheckBox.selected;
         this.applySelectedEffectsToConfig();
         this.tryApplyCurrentPreview();
      }
      
      private function onSweepEffectCheckBoxClick(param1:MouseEvent) : void
      {
         if(!this._sweepEffectCheckBox)
         {
            return;
         }
         this._selectedSweepEffect = this._sweepEffectCheckBox.selected;
         this.applySelectedEffectsToConfig();
         this.tryApplyCurrentPreview();
      }
      
      private function onSparkleEffectCheckBoxClick(param1:MouseEvent) : void
      {
         if(!this._sparkleEffectCheckBox)
         {
            return;
         }
         this._selectedSparkleEffect = this._sparkleEffectCheckBox.selected;
         this.applySelectedEffectsToConfig();
         this.tryApplyCurrentPreview();
      }
      
      private function onTrailEffectCheckBoxClick(param1:MouseEvent) : void
      {
         if(!this._trailEffectCheckBox)
         {
            return;
         }
         this._selectedTrailEffect = this._trailEffectCheckBox.selected;
         this.applySelectedEffectsToConfig();
         this.tryApplyCurrentPreview();
      }
      
      private function onAuraEffectCheckBoxClick(param1:MouseEvent) : void
      {
         if(!this._auraEffectCheckBox)
         {
            return;
         }
         this._selectedAuraEffect = this._auraEffectCheckBox.selected;
         this.applySelectedEffectsToConfig();
         this.tryApplyCurrentPreview();
      }
      
      private function onParticlesEffectCheckBoxClick(param1:MouseEvent) : void
      {
         if(!this._particlesEffectCheckBox)
         {
            return;
         }
         this._selectedParticlesEffect = this._particlesEffectCheckBox.selected;
         this.applySelectedEffectsToConfig();
         this.tryApplyCurrentPreview();
      }
      
      private function onOutlineEffectCheckBoxClick(param1:MouseEvent) : void
      {
         if(!this._outlineEffectCheckBox)
         {
            return;
         }
         this._selectedOutlineEffect = this._outlineEffectCheckBox.selected;
         this.applySelectedEffectsToConfig();
         this.tryApplyCurrentPreview();
      }
      
      private function onEmberEffectCheckBoxClick(param1:MouseEvent) : void
      {
         if(!this._emberEffectCheckBox)
         {
            return;
         }
         this._selectedEmberEffect = this._emberEffectCheckBox.selected;
         this.applySelectedEffectsToConfig();
         this.tryApplyCurrentPreview();
      }
      
      private function onMistEffectCheckBoxClick(param1:MouseEvent) : void
      {
         if(!this._mistEffectCheckBox)
         {
            return;
         }
         this._selectedMistEffect = this._mistEffectCheckBox.selected;
         this.applySelectedEffectsToConfig();
         this.tryApplyCurrentPreview();
      }
      
      private function onDualSweepEffectCheckBoxClick(param1:MouseEvent) : void
      {
         if(!this._dualSweepEffectCheckBox)
         {
            return;
         }
         this._selectedDualSweepEffect = this._dualSweepEffectCheckBox.selected;
         this.applySelectedEffectsToConfig();
         this.tryApplyCurrentPreview();
      }
      
      private function onRippleEffectCheckBoxClick(param1:MouseEvent) : void
      {
         if(!this._rippleEffectCheckBox)
         {
            return;
         }
         this._selectedRippleEffect = this._rippleEffectCheckBox.selected;
         this.applySelectedEffectsToConfig();
         this.tryApplyCurrentPreview();
      }
      
      private function applySelectedEffectsToConfig() : void
      {
         UIConfig.lingQiEffectPulseEnabled = this._selectedPulseEffect;
         UIConfig.lingQiEffectGlowEnabled = this._selectedGlowEffect;
         UIConfig.lingQiEffectSweepEnabled = this._selectedSweepEffect;
         UIConfig.lingQiEffectSparkleEnabled = this._selectedSparkleEffect;
         UIConfig.lingQiEffectTrailEnabled = false;
         UIConfig.lingQiEffectAuraEnabled = false;
         UIConfig.lingQiEffectParticlesEnabled = false;
         UIConfig.lingQiEffectOutlineEnabled = false;
         UIConfig.lingQiEffectEmberEnabled = false;
         UIConfig.lingQiEffectMistEnabled = this._selectedMistEffect;
         UIConfig.lingQiEffectDualSweepEnabled = false;
         UIConfig.lingQiEffectRippleEnabled = false;
      }
      
      private function restoreOriginalEffectsToConfig() : void
      {
         UIConfig.lingQiEffectPulseEnabled = this._originPulseEffect;
         UIConfig.lingQiEffectGlowEnabled = this._originGlowEffect;
         UIConfig.lingQiEffectSweepEnabled = this._originSweepEffect;
         UIConfig.lingQiEffectSparkleEnabled = this._originSparkleEffect;
         UIConfig.lingQiEffectTrailEnabled = false;
         UIConfig.lingQiEffectAuraEnabled = false;
         UIConfig.lingQiEffectParticlesEnabled = false;
         UIConfig.lingQiEffectOutlineEnabled = false;
         UIConfig.lingQiEffectEmberEnabled = false;
         UIConfig.lingQiEffectMistEnabled = this._originMistEffect;
         UIConfig.lingQiEffectDualSweepEnabled = false;
         UIConfig.lingQiEffectRippleEnabled = false;
      }
      
      private function tryApplyCurrentPreview() : void
      {
         try
         {
            this.applyCurrentPreview();
         }
         catch(e:Error)
         {
         }
      }
      
      private function applyCurrentPreview() : void
      {
         this.updatePreviewSpriteAppearance();
      }
      
      private function createTextField(param1:String, param2:uint) : TextField
      {
         var tf:TextField = new TextField();
         tf.defaultTextFormat = new TextFormat(CN.COMMON_FONT,12,param2);
         tf.text = param1;
         tf.width = WIN_WIDTH - PADDING * 2 - 10;
         tf.height = 20;
         tf.mouseEnabled = false;
         tf.selectable = false;
         return tf;
      }
      
      private function onOkClick(param1:MouseEvent) : void
      {
         if(this._selectedFaceId != API.dataCenter.stats.lingFace)
         {
            this._faceRequestSubmitted = true;
            API.client.requestChangeLingQiFace(this._selectedFaceId);
         }
         if(this._selectedColorId != API.dataCenter.stats.lingQiColor)
         {
            this._colorRequestSubmitted = true;
            API.client.requestChangeLingQiColor(this._selectedColorId);
         }
         this.destroy();
      }
      
      private function onCloseClick(param1:MouseEvent) : void
      {
         this.destroy();
      }
      
      public function destroy() : void
      {
         if(!this._faceRequestSubmitted && this._selectedFaceId != API.dataCenter.stats.lingFace || !this._colorRequestSubmitted && this._selectedColorId != API.dataCenter.stats.lingQiColor)
         {
            this._selectedFaceId = API.dataCenter.stats.lingFace;
            this._selectedColorId = API.dataCenter.stats.lingQiColor;
            this._selectedPulseEffect = this._originPulseEffect;
            this._selectedGlowEffect = this._originGlowEffect;
            this._selectedSweepEffect = this._originSweepEffect;
            this._selectedSparkleEffect = this._originSparkleEffect;
            this._selectedTrailEffect = this._originTrailEffect;
            this._selectedAuraEffect = this._originAuraEffect;
            this._selectedParticlesEffect = this._originParticlesEffect;
            this._selectedOutlineEffect = this._originOutlineEffect;
            this._selectedEmberEffect = this._originEmberEffect;
            this._selectedMistEffect = this._originMistEffect;
            this._selectedDualSweepEffect = this._originDualSweepEffect;
            this._selectedRippleEffect = this._originRippleEffect;
            this.restoreOriginalEffectsToConfig();
            this.tryApplyCurrentPreview();
         }
         else
         {
            this.applySelectedEffectsToConfig();
            this.tryApplyCurrentPreview();
         }
         while(numChildren > 0)
         {
            removeChildAt(0);
         }
         this.unregisterPreviewTick();
         if(this._previewSprite && this._previewSprite.parent)
         {
            this._previewSprite.parent.removeChild(this._previewSprite);
         }
         this._previewSprite = null;
         this._previewContainer = null;
         this._faceRequestSubmitted = false;
         this._colorRequestSubmitted = false;
         this._checkBoxes = [];
         this._colorCheckBoxes = [];
         PopUpMananger.removeWindow(this);
         if(_instance == this)
         {
            _instance = null;
         }
      }
   }
}

